#ifndef __SATELLITE_SATELLITE_H_
#define __SATELLITE_SATELLITE_H_

#include <omnetpp.h>

using namespace omnetpp;

// Relay without delay between the GroundStation and every Terminal
class Satellite : public cSimpleModule
{
  protected:
    virtual void handleMessage(cMessage *msg) override;
};

#endif
