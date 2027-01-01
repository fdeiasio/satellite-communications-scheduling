package satellite.simulations;

import satellite.GroundStation;
import satellite.Satellite;
import satellite.Terminal;

network SatelliteNetwork
{
    parameters:
        int numTerminals;

    submodules:
        groundStation: GroundStation
        {
            numGenerators = parent.numTerminals;
        };
        satellite: Satellite;
        terminal[numTerminals]: Terminal;

    connections:
        groundStation.out --> satellite.fromGround;
        satellite.toGround --> groundStation.in;
        for i = 0..numTerminals-1
        {
            satellite.toTerminal++ --> terminal[i].in;
            terminal[i].out --> satellite.fromTerminal++;
        }
}
