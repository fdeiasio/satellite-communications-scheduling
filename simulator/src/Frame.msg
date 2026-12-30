import CodingRateReport;

// What a Terminal needs to know about a packet it receives
struct PacketInfo
{
    int size;
    simtime_t arrivalTime;
}

// A Block serves one Terminal only, at the coding rate it reported
class Block
{
    int terminalId;
    int codingRate @enum(CodingRate);
    PacketInfo packets[];
}

// Frame, from the GroundStation to every Terminal, every slot
packet Frame
{
    Block blocks[];         // Only the blocks in use
}