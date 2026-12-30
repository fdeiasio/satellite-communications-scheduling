#include "Satellite.h"

Define_Module(Satellite);

void Satellite::handleMessage(cMessage *msg)
{
    if (msg->arrivedOn("fromTerminal")) {
        send(msg, "toGround");
        return;
    }

    // Frame from the GroundStation: one copy for each Terminal
    for (int i = 0; i < gateSize("toTerminal"); i++)
        send(msg->dup(), "toTerminal", i);
    delete msg;
}
