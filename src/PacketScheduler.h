#ifndef __SATELLITE_PACKETSCHEDULER_H_
#define __SATELLITE_PACKETSCHEDULER_H_

#include <omnetpp.h>

using namespace omnetpp;

class PacketScheduler : public cSimpleModule
{
  protected:
    virtual void initialize() override;
    virtual void handleMessage(cMessage *msg) override;
};

#endif
