#ifndef __SATELLITE_PACKETGENERATOR_H_
#define __SATELLITE_PACKETGENERATOR_H_

#include <omnetpp.h>

using namespace omnetpp;

class PacketGenerator : public cSimpleModule
{
  private:
    // Local random number generators: one stream for each random variable
    static const int INTERARRIVAL_RNG = 0;
    static const int SIZE_RNG = 1;

    simtime_t meanInterarrivalTime;
    int minPacketSize;
    int maxPacketSize;

    cMessage *arrivalTimer = nullptr;
    simsignal_t packetSizeSignal;

    void scheduleNextArrival();
    void generatePacket();

  protected:
    virtual void initialize() override;
    virtual void handleMessage(cMessage *msg) override;

  public:
    virtual ~PacketGenerator();
};

#endif
