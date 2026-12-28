package satellite;

simple PacketScheduler
{
    gates:
        input fromSatellite;
        input fromGenerator[];
        
        output toSatellite;
}
