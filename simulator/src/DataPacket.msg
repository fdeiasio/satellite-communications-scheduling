// Data packet, from a PacketGenerator to the PacketScheduler, exponential interarrival times, uniform sizes
// Its size is the byte length of the packet, its arrival time is the creation time
// Both fields are already in the cPacket class
packet DataPacket
{
    int terminalId;
}