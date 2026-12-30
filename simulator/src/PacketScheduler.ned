package satellite;

// Keeps one queue for each Terminal and builds a Frame in every slot
simple PacketScheduler
{
    parameters:
        int numBlocks;    // Blocks in a Frame

        @signal[queueLength](type=long);
        @statistic[queueLength](title="packets in all the queues"; record=timeavg,max,vector?);

    gates:
        input fromSatellite;
        input fromGenerator[];

        output toSatellite;
}