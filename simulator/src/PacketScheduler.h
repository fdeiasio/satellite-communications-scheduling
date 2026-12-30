#ifndef __SATELLITE_PACKETSCHEDULER_H_
#define __SATELLITE_PACKETSCHEDULER_H_

#include <queue>
#include <vector>
#include <omnetpp.h>
#include "CodingRateReport_m.h"
#include "DataPacket_m.h"
#include "Frame_m.h"

using namespace omnetpp;

class PacketScheduler : public cSimpleModule
{
  private:
    // Bytes in a frame at each coding rate, from CR_L3 to CR_H3
    static constexpr int FRAME_BYTES[] = {904, 1356, 1808, 2260, 2712, 3164, 3616};
    static constexpr int NO_REPORT = -1;

    int numTerminals;
    int numBlocks;

    std::vector<std::queue<DataPacket *>> queues;    // One for each Terminal
    std::vector<int> codingRates;                    // Reported in the current slot
    int numReports = 0;
    long queueLength = 0;                            // Packets in all the queues

    simsignal_t queueLengthSignal;
    std::vector<simsignal_t> terminalQueueLengthSignals;    // Per-terminal queue length (for binomial CR analysis)

    void receivePacket(DataPacket *packet);
    void receiveReport(CodingRateReport *report);
    void sendFrame();
    std::vector<int> sortTerminals();
    void serveTerminal(int terminalId, Frame *frame);
    int getBlockCapacity(int codingRate) const;

  protected:
    virtual void initialize() override;
    virtual void handleMessage(cMessage *msg) override;

  public:
    virtual ~PacketScheduler();
};

#endif
