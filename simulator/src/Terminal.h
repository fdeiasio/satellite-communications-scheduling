#ifndef __SATELLITE_TERMINAL_H_
#define __SATELLITE_TERMINAL_H_

#include <omnetpp.h>
#include "Frame_m.h"

using namespace omnetpp;

class Terminal : public cSimpleModule
{
  private:
    simtime_t slotDuration;

    cMessage *slotTimer = nullptr;
    simsignal_t codingRateSignal;
    simsignal_t responseTimeSignal;
    simsignal_t receivedBytesSignal;
    simsignal_t receivedBlocksSignal;    // Per-terminal block allocation (fairness in binomial scenario)

    void sendCodingRateReport();
    void receiveFrame(const Frame *frame);

  protected:
    virtual void initialize() override;
    virtual void handleMessage(cMessage *msg) override;

  public:
    virtual ~Terminal();
};

#endif
