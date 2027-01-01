package satellite;

import satellite.PacketScheduler;
import satellite.PacketGenerator;

module GroundStation
{
    parameters:
        int numGenerators;

    gates:
        input in;
        output out;

    submodules:
        packetScheduler: PacketScheduler;
        packetGenerator[numGenerators]: PacketGenerator;

    connections:
        in --> packetScheduler.fromSatellite;
        packetScheduler.toSatellite --> out;
        for i = 0..numGenerators-1
        {
            packetGenerator[i].out --> packetScheduler.fromGenerator++;
        }
}
