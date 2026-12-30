import CodingRateReport;

// What a Terminal needs to know about a packet it receives.
struct PacketInfo
{
    int size;
    simtime_t arrivalTime;
}

// A block serves one terminal only, at the coding rate it reported.
class Block
{
    int terminalId;
    int codingRate @enum(CodingRate);
    PacketInfo packets[];
}

// Frame, from the Ground Station to the Terminal, every slot.
packet Frame
{
    Block blocks[];         // only the blocks in use, at most M
}