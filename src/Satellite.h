#ifndef __SATELLITE_SATELLITE_H_
#define __SATELLITE_SATELLITE_H_

#include <omnetpp.h>

using namespace omnetpp;

class Satellite : public cSimpleModule
{
  protected:
    virtual void initialize() override;
    virtual void handleMessage(cMessage *msg) override;
};

#endif
