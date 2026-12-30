package satellite;

// Reports a coding rate in every slot and receives every Frame
simple Terminal
{
    parameters:
        double slotDuration @unit(s);
        volatile int codingRate;    // From CR_L3 (0) to CR_H3 (6)

        @signal[codingRate](type=long);
        @signal[responseTime](type=simtime_t);
        @signal[receivedBytes](type=long);
        @signal[receivedBlocks](type=long);    
        @statistic[codingRate](title="reported coding rate"; record=count,mean,histogram);
        @statistic[responseTime](title="packet response time"; unit=s; record=count,mean,max,vector?);
        @statistic[receivedBytes](title="bytes received"; unit=B; record=sum);
        @statistic[receivedBlocks](title="blocks received per slot"; record=sum,mean); 

    gates:
        input in;
        output out;
}