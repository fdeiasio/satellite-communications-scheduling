#ifndef __SATELLITE_TERMINAL_H_
#define __SATELLITE_TERMINAL_H_

#include <omnetpp.h>

using namespace omnetpp;

class Terminal : public cSimpleModule
{
  protected:
    virtual void initialize() override;
    virtual void handleMessage(cMessage *msg) override;
};

#endif
