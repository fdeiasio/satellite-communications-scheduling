package satellite;

// Generates the packets destined to one terminal.
simple PacketGenerator
{
    parameters:
        double meanInterarrivalTime @unit(s);    // exponential distribution
        int minPacketSize @unit(B);              // uniform distribution, extremes included
        int maxPacketSize @unit(B);

        @signal[packetSize](type=long);
        @statistic[packetSize](title="size of the generated packets"; unit=B; record=count,mean,min,max,sum);

    gates:
        output out;
}