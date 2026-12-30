#include "PacketScheduler.h"

Define_Module(PacketScheduler);

void PacketScheduler::initialize()
{

}

void PacketScheduler::handleMessage(cMessage *msg)
{
    delete msg;    // TODO: temporary, until the queues are implemented
}
