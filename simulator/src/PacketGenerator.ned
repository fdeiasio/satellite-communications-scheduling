package satellite;

// Generates the packets destined to one Terminal
simple PacketGenerator
{
    parameters:
        double meanInterarrivalTime @unit(s);    // Exponential distribution
        int minPacketSize @unit(B);              // Uniform distribution, extremes included
        int maxPacketSize @unit(B);

        @signal[packetSize](type=long);
        @statistic[packetSize](title="size of the generated packets"; unit=B; record=count,mean,min,max,sum);

    gates:
        output out;
}