#include "Terminal.h"
#include "CodingRateReport_m.h"

Define_Module(Terminal);

void Terminal::initialize()
{
    slotDuration = par("slotDuration");
    if (slotDuration <= 0)
        throw cRuntimeError("slotDuration must be positive");

    codingRateSignal = registerSignal("codingRate");
    responseTimeSignal = registerSignal("responseTime");
    receivedBytesSignal = registerSignal("receivedBytes");
    receivedBlocksSignal = registerSignal("receivedBlocks");   

    slotTimer = new cMessage("slotTimer");
    scheduleAfter(slotDuration, slotTimer);
}

void Terminal::handleMessage(cMessage *msg)
{
    if (msg == slotTimer) {
        sendCodingRateReport();
        scheduleAfter(slotDuration, slotTimer);
    }
    else {
        Frame *frame = check_and_cast<Frame *>(msg);
        receiveFrame(frame);
        delete frame;
    }
}

void Terminal::sendCodingRateReport()
{
    int codingRate = par("codingRate");
    if (codingRate < CR_L3 || codingRate > CR_H3)
        throw cRuntimeError("Invalid coding rate: %d", codingRate);

    CodingRateReport *report = new CodingRateReport("codingRateReport");
    report->setTerminalId(getIndex());
    report->setCodingRate(codingRate);

    emit(codingRateSignal, codingRate);
    send(report, "out");
}

void Terminal::receiveFrame(const Frame *frame)
{
    long blocksCount = 0;

    for (size_t i = 0; i < frame->getBlocksArraySize(); i++) {
        const Block& block = frame->getBlocks(i);
        if (block.getTerminalId() != getIndex())
            continue;    // Block for another Terminal

        blocksCount++;
        for (size_t j = 0; j < block.getPacketsArraySize(); j++) {
            const PacketInfo& packet = block.getPackets(j);
            emit(responseTimeSignal, simTime() - packet.arrivalTime);
            emit(receivedBytesSignal, packet.size);
        }
    }

    emit(receivedBlocksSignal, blocksCount);
}

Terminal::~Terminal()
{
    cancelAndDelete(slotTimer);
}
