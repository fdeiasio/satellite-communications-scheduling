#include "PacketScheduler.h"
#include <algorithm>
#include <string>

Define_Module(PacketScheduler);

void PacketScheduler::initialize()
{
    numTerminals = gateSize("fromGenerator");
    numBlocks = par("numBlocks");
    if (numBlocks <= 0)
        throw cRuntimeError("numBlocks must be positive");

    queues.resize(numTerminals);
    codingRates.assign(numTerminals, NO_REPORT);

    queueLengthSignal = registerSignal("queueLength");
    emit(queueLengthSignal, queueLength);

    // Register one queue-length signal per Terminal (needed for per-terminal stability in the binomial scenario)
    terminalQueueLengthSignals.resize(numTerminals);
    cProperty *statisticTemplate = getProperties()->get("statisticTemplate", "terminalQueueLength");
    for (int i = 0; i < numTerminals; i++) {
        std::string name = "terminalQueueLength-" + std::to_string(i);
        terminalQueueLengthSignals[i] = registerSignal(name.c_str());
        getEnvir()->addResultRecorders(this, terminalQueueLengthSignals[i], name.c_str(), statisticTemplate);
        emit(terminalQueueLengthSignals[i], 0L);
    }
}

void PacketScheduler::handleMessage(cMessage *msg)
{
    if (msg->arrivedOn("fromGenerator"))
        receivePacket(check_and_cast<DataPacket *>(msg));
    else if (msg->arrivedOn("fromSatellite"))
        receiveReport(check_and_cast<CodingRateReport *>(msg));
    else
        throw cRuntimeError("Unexpected message %s on gate %s", msg->getName(), msg->getArrivalGate()->getFullName());
}

void PacketScheduler::receivePacket(DataPacket *packet)
{
    if (packet->getByteLength() > getBlockCapacity(CR_H3))
        throw cRuntimeError("A packet of %d bytes can never be sent with %d blocks", (int)packet->getByteLength(), numBlocks);

    int terminalId = packet->getTerminalId();
    queues[terminalId].push(packet);
    queueLength++;
    emit(queueLengthSignal, queueLength);
    emit(terminalQueueLengthSignals[terminalId], (long)queues[terminalId].size());
}

void PacketScheduler::receiveReport(CodingRateReport *report)
{
    int terminalId = report->getTerminalId();
    if (codingRates[terminalId] != NO_REPORT)
        throw cRuntimeError("Terminal %d sent two reports in the same slot", terminalId);

    codingRates[terminalId] = report->getCodingRate();
    numReports++;
    delete report;

    // The frame can be built only when every Terminal has sent its report
    if (numReports == numTerminals) {
        sendFrame();
        codingRates.assign(numTerminals, NO_REPORT);
        numReports = 0;
    }
}

void PacketScheduler::sendFrame()
{
    Frame *frame = new Frame("frame");

    for (int terminalId : sortTerminals())
        serveTerminal(terminalId, frame);

    EV_DETAIL << "Frame with " << frame->getBlocksArraySize() << " blocks, " << queueLength << " packets still in the queues" << endl;
    emit(queueLengthSignal, queueLength);
    send(frame, "toSatellite");
}

// Terminals by decreasing coding rate, ties in random order
std::vector<int> PacketScheduler::sortTerminals()
{
    std::vector<int> order(numTerminals);
    for (int i = 0; i < numTerminals; i++)
        order[i] = i;

    // Random permutation, then a sort that does not change the order of the ties
    for (int i = numTerminals - 1; i > 0; i--)
        std::swap(order[i], order[intuniform(0, i)]);
    std::stable_sort(order.begin(), order.end(), [this](int a, int b) {
        return codingRates[a] > codingRates[b];
    });

    return order;
}

// Moves packets from the queue of a Terminal to the frame, first fit
void PacketScheduler::serveTerminal(int terminalId, Frame *frame)
{
    std::queue<DataPacket *>& queue = queues[terminalId];
    size_t initialSize = queue.size();
    int blockCapacity = getBlockCapacity(codingRates[terminalId]);
    size_t firstBlock = frame->getBlocksArraySize();
    std::vector<int> freeBytes;    // One value for each block of this Terminal

    while (!queue.empty()) {
        DataPacket *packet = queue.front();
        int size = packet->getByteLength();

        // First block of this Terminal with enough space
        size_t i = 0;
        while (i < freeBytes.size() && freeBytes[i] < size)
            i++;

        if (i == freeBytes.size()) {
            // A new block is needed: if it is not possible, the whole queue waits
            if (size > blockCapacity || (int)frame->getBlocksArraySize() == numBlocks)
                break;

            Block block;
            block.setTerminalId(terminalId);
            block.setCodingRate(codingRates[terminalId]);
            frame->appendBlocks(block);
            freeBytes.push_back(blockCapacity);
        }

        PacketInfo info;
        info.size = size;
        info.arrivalTime = packet->getCreationTime();
        frame->getBlocksForUpdate(firstBlock + i).appendPackets(info);
        freeBytes[i] -= size;

        queue.pop();
        queueLength--;
        delete packet;
    }

    if (queue.size() != initialSize)
        emit(terminalQueueLengthSignals[terminalId], (long)queue.size());
}

int PacketScheduler::getBlockCapacity(int codingRate) const
{
    return FRAME_BYTES[codingRate] / numBlocks;    // Rounded down
}

PacketScheduler::~PacketScheduler()
{
    for (auto& queue : queues) {
        while (!queue.empty()) {
            delete queue.front();
            queue.pop();
        }
    }
}
