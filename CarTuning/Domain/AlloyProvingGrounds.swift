import Foundation

enum AlloyProvingGrounds {
    static let all: [AlloyCircuit] = [
        foundryLoop(), northPier(), juniperPass(), kilnRing(),
        airportWest(), mapleEsses(), glasshouseGP(), quarryRise(),
        clocktowerMile(), harborChain(), ploverPark(), amberRidge(),
        stationCut(), dryLakeSouth(), atlasWorks(), crescentVale(),
        beaconPoint(), wisteriaHill(), palisadeDrive(), marshGate(),
        granarySprint(), bluewaterBowl(), copperBridge(), highfieldGP(),
        marketSwitch(), basaltRun(), aerodromeEast(), sparrowBank(),
        larchCrest(), reservoirRing(), thunderMill(), orchardLane(),
        asterDowns(), silverViaduct(), relaySummit(), grandCanal(),
    ]

    private static func foundryLoop() -> AlloyCircuit {
        AlloyCircuit(id: "foundry-loop", name: "Foundry Loop",
            detail: "A short proving loop winds between the old casting sheds.", lengthKM: 2.4, corners: 8, traction: 0.98)
    }

    private static func northPier() -> AlloyCircuit {
        AlloyCircuit(id: "north-pier", name: "North Pier",
            detail: "A dockside straight meets two hard braking zones by the cranes.", lengthKM: 3.2, corners: 6, traction: 0.95)
    }

    private static func juniperPass() -> AlloyCircuit {
        AlloyCircuit(id: "juniper-pass", name: "Juniper Pass",
            detail: "A rising mountain road links tight switchbacks through pines.", lengthKM: 4.1, corners: 15, traction: 0.92)
    }

    private static func kilnRing() -> AlloyCircuit {
        AlloyCircuit(id: "kiln-ring", name: "Kiln Ring",
            detail: "A compact technical circuit wraps the old tile works.", lengthKM: 2.1, corners: 9, traction: 1.01)
    }

    private static func airportWest() -> AlloyCircuit {
        AlloyCircuit(id: "airport-west", name: "Airport West",
            detail: "Wide runway concrete favors power and clean upshifts.", lengthKM: 3.6, corners: 4, traction: 1.04)
    }

    private static func mapleEsses() -> AlloyCircuit {
        AlloyCircuit(id: "maple-esses", name: "Maple Esses",
            detail: "A wooded sequence of linked bends rewards quick turn-in.", lengthKM: 2.7, corners: 12, traction: 0.97)
    }

    private static func glasshouseGP() -> AlloyCircuit {
        AlloyCircuit(id: "glasshouse-gp", name: "Glasshouse GP",
            detail: "Fast sweepers alternate with a chicane by the conservatory.", lengthKM: 4.5, corners: 14, traction: 1.02)
    }

    private static func quarryRise() -> AlloyCircuit {
        AlloyCircuit(id: "quarry-rise", name: "Quarry Rise",
            detail: "Broken pavement climbs through three levels of the quarry.", lengthKM: 3.4, corners: 11, traction: 0.92)
    }

    private static func clocktowerMile() -> AlloyCircuit {
        AlloyCircuit(id: "clocktower-mile", name: "Clocktower Mile",
            detail: "A short street course pivots around a cobbled clock square.", lengthKM: 1.7, corners: 5, traction: 0.99)
    }

    private static func harborChain() -> AlloyCircuit {
        AlloyCircuit(id: "harbor-chain", name: "Harbor Chain",
            detail: "Loading ramps and bridge joints interrupt the harbor sweeper.", lengthKM: 3.5, corners: 9, traction: 0.95)
    }

    private static func ploverPark() -> AlloyCircuit {
        AlloyCircuit(id: "plover-park", name: "Plover Park",
            detail: "A fast club circuit uses level asphalt and wide corner entries.", lengthKM: 2.9, corners: 10, traction: 1.03)
    }

    private static func amberRidge() -> AlloyCircuit {
        AlloyCircuit(id: "amber-ridge", name: "Amber Ridge",
            detail: "A blind crest leads into a tight climbing hairpin.", lengthKM: 4.3, corners: 13, traction: 0.94)
    }

    private static func stationCut() -> AlloyCircuit {
        AlloyCircuit(id: "station-cut", name: "Station Cut",
            detail: "A concrete underpass opens onto a short railway-side straight.", lengthKM: 2.2, corners: 7, traction: 0.96)
    }

    private static func dryLakeSouth() -> AlloyCircuit {
        AlloyCircuit(id: "dry-lake-south", name: "Dry Lake South",
            detail: "Two long straights cross the salt basin before a fast return.", lengthKM: 5.2, corners: 5, traction: 1.02)
    }

    private static func atlasWorks() -> AlloyCircuit {
        AlloyCircuit(id: "atlas-works", name: "Atlas Works",
            detail: "A narrow industrial loop threads a line of loading bays.", lengthKM: 3.3, corners: 12, traction: 1.00)
    }

    private static func crescentVale() -> AlloyCircuit {
        AlloyCircuit(id: "crescent-vale", name: "Crescent Vale",
            detail: "Long, climbing sweepers demand a settled rear axle.", lengthKM: 4.0, corners: 11, traction: 0.98)
    }

    private static func beaconPoint() -> AlloyCircuit {
        AlloyCircuit(id: "beacon-point", name: "Beacon Point",
            detail: "A windy coastal road runs out to the old lighthouse.", lengthKM: 3.1, corners: 8, traction: 0.94)
    }

    private static func wisteriaHill() -> AlloyCircuit {
        AlloyCircuit(id: "wisteria-hill", name: "Wisteria Hill",
            detail: "A sequence of uphill hairpins passes stone-walled gardens.", lengthKM: 2.6, corners: 11, traction: 0.93)
    }

    private static func palisadeDrive() -> AlloyCircuit {
        AlloyCircuit(id: "palisade-drive", name: "Palisade Drive",
            detail: "A long exposed ridge rewards stability across successive crests.", lengthKM: 4.6, corners: 16, traction: 0.95)
    }

    private static func marshGate() -> AlloyCircuit {
        AlloyCircuit(id: "marsh-gate", name: "Marsh Gate",
            detail: "A low-lying service road has damp seams at corner exits.", lengthKM: 2.8, corners: 9, traction: 0.91)
    }

    private static func granarySprint() -> AlloyCircuit {
        AlloyCircuit(id: "granary-sprint", name: "Granary Sprint",
            detail: "Three squared-off corners connect two narrow yard straights.", lengthKM: 1.9, corners: 6, traction: 0.97)
    }

    private static func bluewaterBowl() -> AlloyCircuit {
        AlloyCircuit(id: "bluewater-bowl", name: "Bluewater Bowl",
            detail: "Banked, constant-radius bends keep speeds high beside the lake.", lengthKM: 3.8, corners: 7, traction: 1.05)
    }

    private static func copperBridge() -> AlloyCircuit {
        AlloyCircuit(id: "copper-bridge", name: "Copper Bridge",
            detail: "Expansion joints break up a tight pair of bridge approaches.", lengthKM: 3.0, corners: 10, traction: 0.96)
    }

    private static func highfieldGP() -> AlloyCircuit {
        AlloyCircuit(id: "highfield-gp", name: "Highfield GP",
            detail: "A full-length club venue with three distinct technical sectors.", lengthKM: 5.1, corners: 17, traction: 1.03)
    }

    private static func marketSwitch() -> AlloyCircuit {
        AlloyCircuit(id: "market-switch", name: "Market Switch",
            detail: "Short acceleration zones link the turns of a market district.", lengthKM: 2.3, corners: 10, traction: 0.95)
    }

    private static func basaltRun() -> AlloyCircuit {
        AlloyCircuit(id: "basalt-run", name: "Basalt Run",
            detail: "A narrow volcanic plateau road alternates rough and smooth tarmac.", lengthKM: 4.2, corners: 12, traction: 0.93)
    }

    private static func aerodromeEast() -> AlloyCircuit {
        AlloyCircuit(id: "aerodrome-east", name: "Aerodrome East",
            detail: "A former taxiway connects two long high-speed sections.", lengthKM: 4.4, corners: 6, traction: 1.04)
    }

    private static func sparrowBank() -> AlloyCircuit {
        AlloyCircuit(id: "sparrow-bank", name: "Sparrow Bank",
            detail: "A flowing riverside loop ends with a tight decreasing-radius turn.", lengthKM: 2.5, corners: 8, traction: 0.98)
    }

    private static func larchCrest() -> AlloyCircuit {
        AlloyCircuit(id: "larch-crest", name: "Larch Crest",
            detail: "A wooded summit road hides the apex behind each crest.", lengthKM: 3.7, corners: 14, traction: 0.94)
    }

    private static func reservoirRing() -> AlloyCircuit {
        AlloyCircuit(id: "reservoir-ring", name: "Reservoir Ring",
            detail: "A fast maintenance road follows the edge of a reservoir.", lengthKM: 4.8, corners: 10, traction: 1.00)
    }

    private static func thunderMill() -> AlloyCircuit {
        AlloyCircuit(id: "thunder-mill", name: "Thunder Mill",
            detail: "A narrow mill-race crossing separates two sets of linked bends.", lengthKM: 3.2, corners: 11, traction: 0.97)
    }

    private static func orchardLane() -> AlloyCircuit {
        AlloyCircuit(id: "orchard-lane", name: "Orchard Lane",
            detail: "Short straights pass between a line of trees and stone walls.", lengthKM: 2.4, corners: 9, traction: 0.92)
    }

    private static func asterDowns() -> AlloyCircuit {
        AlloyCircuit(id: "aster-downs", name: "Aster Downs",
            detail: "An open grassland circuit mixes constant-radius and tightening turns.", lengthKM: 4.7, corners: 13, traction: 1.01)
    }

    private static func silverViaduct() -> AlloyCircuit {
        AlloyCircuit(id: "silver-viaduct", name: "Silver Viaduct",
            detail: "A long bridge deck gives way to a twisting descent.", lengthKM: 3.9, corners: 12, traction: 0.96)
    }

    private static func relaySummit() -> AlloyCircuit {
        AlloyCircuit(id: "relay-summit", name: "Relay Summit",
            detail: "A difficult climb ends at the summit communications station.", lengthKM: 5.0, corners: 19, traction: 0.93)
    }

    private static func grandCanal() -> AlloyCircuit {
        AlloyCircuit(id: "grand-canal", name: "Grand Canal",
            detail: "A long canal road turns through a succession of lock gates.", lengthKM: 5.3, corners: 15, traction: 0.98)
    }

}
