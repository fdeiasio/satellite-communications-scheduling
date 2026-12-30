// Coding rates, from the lowest to the highest.
enum CodingRate
{
    CR_L3 = 0;
    CR_L2 = 1;
    CR_L1 = 2;
    CR_R = 3;
    CR_H1 = 4;
    CR_H2 = 5;
    CR_H3 = 6;
}

// Coding rate, from a Terminal to the Ground Station, every slot.
message CodingRateReport
{
    int terminalId;
    int codingRate @enum(CodingRate);
}