#include "PacketGenerator.h"
#include "DataPacket_m.h"

Define_Module(PacketGenerator);

void PacketGenerator::initialize()
{
    meanInterarrivalTime = par("meanInterarrivalTime");
    minPacketSize = par("minPacketSize");
    maxPacketSize = par("maxPacketSize");

    if (meanInterarrivalTime <= 0)
        throw cRuntimeError("meanInterarrivalTime must be positive");
    if (minPacketSize <= 0 || minPacketSize > maxPacketSize)
        throw cRuntimeError("Invalid packet size range [%d, %d]", minPacketSize, maxPacketSize);

    packetSizeSignal = registerSignal("packetSize");

    arrivalTimer = new cMessage("arrivalTimer");
    scheduleNextArrival();
}

void PacketGenerator::handleMessage(cMessage *msg)
{
    if (msg != arrivalTimer)
        throw cRuntimeError("Unexpected message: %s", msg->getName());

    generatePacket();
    scheduleNextArrival();
}

void PacketGenerator::scheduleNextArrival()
{
    scheduleAfter(exponential(meanInterarrivalTime, INTERARRIVAL_RNG), arrivalTimer);
}

void PacketGenerator::generatePacket()
{
    int size = intuniform(minPacketSize, maxPacketSize, SIZE_RNG);

    DataPacket *packet = new DataPacket("dataPacket");
    packet->setTerminalId(getIndex());
    packet->setByteLength(size);

    EV_DETAIL << "New packet of " << size << " bytes for terminal " << getIndex() << endl;
    emit(packetSizeSignal, size);
    send(packet, "out");
}

PacketGenerator::~PacketGenerator()
{
    cancelAndDelete(arrivalTimer);
}
