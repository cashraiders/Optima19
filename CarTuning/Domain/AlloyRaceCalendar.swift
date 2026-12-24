import Foundation

enum AlloyRaceCalendar {
    static let all: [AlloyRace] = [
        foundryLoopClubSprint(), foundryLoopProChallenge(), northPierPaddockCup(), northPierApexTrophy(),
        juniperPassTimeAttack(), juniperPassEliteTrial(), kilnRingOpenTrophy(), kilnRingChampionsRun(),
        airportWestDriversCup(), airportWestGoldInvitational(), mapleEssesClubTrial(), mapleEssesMastersCup(),
        glasshouseGPClubSprint(), glasshouseGPProChallenge(), quarryRisePaddockCup(), quarryRiseApexTrophy(),
        clocktowerMileTimeAttack(), clocktowerMileEliteTrial(), harborChainOpenTrophy(), harborChainChampionsRun(),
        ploverParkDriversCup(), ploverParkGoldInvitational(), amberRidgeClubTrial(), amberRidgeMastersCup(),
        stationCutClubSprint(), stationCutProChallenge(), dryLakeSouthPaddockCup(), dryLakeSouthApexTrophy(),
        atlasWorksTimeAttack(), atlasWorksEliteTrial(), crescentValeOpenTrophy(), crescentValeChampionsRun(),
        beaconPointDriversCup(), beaconPointGoldInvitational(), wisteriaHillClubTrial(), wisteriaHillMastersCup(),
        palisadeDriveClubSprint(), palisadeDriveProChallenge(), marshGatePaddockCup(), marshGateApexTrophy(),
        granarySprintTimeAttack(), granarySprintEliteTrial(), bluewaterBowlOpenTrophy(), bluewaterBowlChampionsRun(),
        copperBridgeDriversCup(), copperBridgeGoldInvitational(), highfieldGPClubTrial(), highfieldGPMastersCup(),
        marketSwitchClubSprint(), marketSwitchProChallenge(), basaltRunPaddockCup(), basaltRunApexTrophy(),
        aerodromeEastTimeAttack(), aerodromeEastEliteTrial(), sparrowBankOpenTrophy(), sparrowBankChampionsRun(),
        larchCrestDriversCup(), larchCrestGoldInvitational(), reservoirRingClubTrial(), reservoirRingMastersCup(),
        thunderMillClubSprint(), thunderMillProChallenge(), orchardLanePaddockCup(), orchardLaneApexTrophy(),
        asterDownsTimeAttack(), asterDownsEliteTrial(), silverViaductOpenTrophy(), silverViaductChampionsRun(),
        relaySummitDriversCup(), relaySummitGoldInvitational(), grandCanalClubTrial(), grandCanalMastersCup(),
    ]

    private static func foundryLoopClubSprint() -> AlloyRace {
        AlloyRace(id: "foundry-loop-club-sprint", name: "Foundry Loop Club Sprint",
            detail: "Club timing is open to road cars. A short proving loop winds between the old casting sheds.", circuitID: "foundry-loop",
            reward: 850, targetTime: 83.92, reputation: 0)
    }

    private static func foundryLoopProChallenge() -> AlloyRace {
        AlloyRace(id: "foundry-loop-pro-challenge", name: "Foundry Loop Pro Challenge",
            detail: "The invitational sets a tighter benchmark for developed cars. A short proving loop winds between the old casting sheds.", circuitID: "foundry-loop",
            reward: 1700, targetTime: 74.22, reputation: 22)
    }

    private static func northPierPaddockCup() -> AlloyRace {
        AlloyRace(id: "north-pier-paddock-cup", name: "North Pier Paddock Cup",
            detail: "Club timing is open to road cars. A dockside straight meets two hard braking zones by the cranes.", circuitID: "north-pier",
            reward: 940, targetTime: 111.5, reputation: 0)
    }

    private static func northPierApexTrophy() -> AlloyRace {
        AlloyRace(id: "north-pier-apex-trophy", name: "North Pier Apex Trophy",
            detail: "The invitational sets a tighter benchmark for developed cars. A dockside straight meets two hard braking zones by the cranes.", circuitID: "north-pier",
            reward: 1790, targetTime: 98.56, reputation: 22)
    }

    private static func juniperPassTimeAttack() -> AlloyRace {
        AlloyRace(id: "juniper-pass-time-attack", name: "Juniper Pass Time Attack",
            detail: "Club timing is open to road cars. A rising mountain road links tight switchbacks through pines.", circuitID: "juniper-pass",
            reward: 1030, targetTime: 151.23, reputation: 0)
    }

    private static func juniperPassEliteTrial() -> AlloyRace {
        AlloyRace(id: "juniper-pass-elite-trial", name: "Juniper Pass Elite Trial",
            detail: "The invitational sets a tighter benchmark for developed cars. A rising mountain road links tight switchbacks through pines.", circuitID: "juniper-pass",
            reward: 1880, targetTime: 133.95, reputation: 22)
    }

    private static func kilnRingOpenTrophy() -> AlloyRace {
        AlloyRace(id: "kiln-ring-open-trophy", name: "Kiln Ring Open Trophy",
            detail: "Club timing is open to road cars. A compact technical circuit wraps the old tile works.", circuitID: "kiln-ring",
            reward: 1120, targetTime: 71.45, reputation: 3)
    }

    private static func kilnRingChampionsRun() -> AlloyRace {
        AlloyRace(id: "kiln-ring-champions-run", name: "Kiln Ring Champions Run",
            detail: "The invitational sets a tighter benchmark for developed cars. A compact technical circuit wraps the old tile works.", circuitID: "kiln-ring",
            reward: 1970, targetTime: 63.38, reputation: 25)
    }

    private static func airportWestDriversCup() -> AlloyRace {
        AlloyRace(id: "airport-west-drivers-cup", name: "Airport West Drivers Cup",
            detail: "Club timing is open to road cars. Wide runway concrete favors power and clean upshifts.", circuitID: "airport-west",
            reward: 1210, targetTime: 111.15, reputation: 6)
    }

    private static func airportWestGoldInvitational() -> AlloyRace {
        AlloyRace(id: "airport-west-gold-invitational", name: "Airport West Gold Invitational",
            detail: "The invitational sets a tighter benchmark for developed cars. Wide runway concrete favors power and clean upshifts.", circuitID: "airport-west",
            reward: 2060, targetTime: 98.41, reputation: 28)
    }

    private static func mapleEssesClubTrial() -> AlloyRace {
        AlloyRace(id: "maple-esses-club-trial", name: "Maple Esses Club Trial",
            detail: "Club timing is open to road cars. A wooded sequence of linked bends rewards quick turn-in.", circuitID: "maple-esses",
            reward: 1300, targetTime: 94.56, reputation: 9)
    }

    private static func mapleEssesMastersCup() -> AlloyRace {
        AlloyRace(id: "maple-esses-masters-cup", name: "Maple Esses Masters Cup",
            detail: "The invitational sets a tighter benchmark for developed cars. A wooded sequence of linked bends rewards quick turn-in.", circuitID: "maple-esses",
            reward: 2150, targetTime: 83.99, reputation: 31)
    }

    private static func glasshouseGPClubSprint() -> AlloyRace {
        AlloyRace(id: "glasshouse-gp-club-sprint", name: "Glasshouse GP Club Sprint",
            detail: "Club timing is open to road cars. Fast sweepers alternate with a chicane by the conservatory.", circuitID: "glasshouse-gp",
            reward: 1390, targetTime: 145.78, reputation: 12)
    }

    private static func glasshouseGPProChallenge() -> AlloyRace {
        AlloyRace(id: "glasshouse-gp-pro-challenge", name: "Glasshouse GP Pro Challenge",
            detail: "The invitational sets a tighter benchmark for developed cars. Fast sweepers alternate with a chicane by the conservatory.", circuitID: "glasshouse-gp",
            reward: 2240, targetTime: 129.45, reputation: 34)
    }

    private static func quarryRisePaddockCup() -> AlloyRace {
        AlloyRace(id: "quarry-rise-paddock-cup", name: "Quarry Rise Paddock Cup",
            detail: "Club timing is open to road cars. Broken pavement climbs through three levels of the quarry.", circuitID: "quarry-rise",
            reward: 1480, targetTime: 120.96, reputation: 15)
    }

    private static func quarryRiseApexTrophy() -> AlloyRace {
        AlloyRace(id: "quarry-rise-apex-trophy", name: "Quarry Rise Apex Trophy",
            detail: "The invitational sets a tighter benchmark for developed cars. Broken pavement climbs through three levels of the quarry.", circuitID: "quarry-rise",
            reward: 2330, targetTime: 107.47, reputation: 37)
    }

    private static func clocktowerMileTimeAttack() -> AlloyRace {
        AlloyRace(id: "clocktower-mile-time-attack", name: "Clocktower Mile Time Attack",
            detail: "Club timing is open to road cars. A short street course pivots around a cobbled clock square.", circuitID: "clocktower-mile",
            reward: 1570, targetTime: 55.82, reputation: 18)
    }

    private static func clocktowerMileEliteTrial() -> AlloyRace {
        AlloyRace(id: "clocktower-mile-elite-trial", name: "Clocktower Mile Elite Trial",
            detail: "The invitational sets a tighter benchmark for developed cars. A short street course pivots around a cobbled clock square.", circuitID: "clocktower-mile",
            reward: 2420, targetTime: 49.62, reputation: 40)
    }

    private static func harborChainOpenTrophy() -> AlloyRace {
        AlloyRace(id: "harbor-chain-open-trophy", name: "Harbor Chain Open Trophy",
            detail: "Club timing is open to road cars. Loading ramps and bridge joints interrupt the harbor sweeper.", circuitID: "harbor-chain",
            reward: 1660, targetTime: 117.96, reputation: 21)
    }

    private static func harborChainChampionsRun() -> AlloyRace {
        AlloyRace(id: "harbor-chain-champions-run", name: "Harbor Chain Champions Run",
            detail: "The invitational sets a tighter benchmark for developed cars. Loading ramps and bridge joints interrupt the harbor sweeper.", circuitID: "harbor-chain",
            reward: 2510, targetTime: 104.9, reputation: 43)
    }

    private static func ploverParkDriversCup() -> AlloyRace {
        AlloyRace(id: "plover-park-drivers-cup", name: "Plover Park Drivers Cup",
            detail: "Club timing is open to road cars. A fast club circuit uses level asphalt and wide corner entries.", circuitID: "plover-park",
            reward: 1750, targetTime: 91.68, reputation: 24)
    }

    private static func ploverParkGoldInvitational() -> AlloyRace {
        AlloyRace(id: "plover-park-gold-invitational", name: "Plover Park Gold Invitational",
            detail: "The invitational sets a tighter benchmark for developed cars. A fast club circuit uses level asphalt and wide corner entries.", circuitID: "plover-park",
            reward: 2600, targetTime: 81.64, reputation: 46)
    }

    private static func amberRidgeClubTrial() -> AlloyRace {
        AlloyRace(id: "amber-ridge-club-trial", name: "Amber Ridge Club Trial",
            detail: "Club timing is open to road cars. A blind crest leads into a tight climbing hairpin.", circuitID: "amber-ridge",
            reward: 1840, targetTime: 146.03, reputation: 27)
    }

    private static func amberRidgeMastersCup() -> AlloyRace {
        AlloyRace(id: "amber-ridge-masters-cup", name: "Amber Ridge Masters Cup",
            detail: "The invitational sets a tighter benchmark for developed cars. A blind crest leads into a tight climbing hairpin.", circuitID: "amber-ridge",
            reward: 2690, targetTime: 130.06, reputation: 49)
    }

    private static func stationCutClubSprint() -> AlloyRace {
        AlloyRace(id: "station-cut-club-sprint", name: "Station Cut Club Sprint",
            detail: "Club timing is open to road cars. A concrete underpass opens onto a short railway-side straight.", circuitID: "station-cut",
            reward: 1930, targetTime: 73.07, reputation: 30)
    }

    private static func stationCutProChallenge() -> AlloyRace {
        AlloyRace(id: "station-cut-pro-challenge", name: "Station Cut Pro Challenge",
            detail: "The invitational sets a tighter benchmark for developed cars. A concrete underpass opens onto a short railway-side straight.", circuitID: "station-cut",
            reward: 2780, targetTime: 65.13, reputation: 52)
    }

    private static func dryLakeSouthPaddockCup() -> AlloyRace {
        AlloyRace(id: "dry-lake-south-paddock-cup", name: "Dry Lake South Paddock Cup",
            detail: "Club timing is open to road cars. Two long straights cross the salt basin before a fast return.", circuitID: "dry-lake-south",
            reward: 2020, targetTime: 154.8, reputation: 33)
    }

    private static func dryLakeSouthApexTrophy() -> AlloyRace {
        AlloyRace(id: "dry-lake-south-apex-trophy", name: "Dry Lake South Apex Trophy",
            detail: "The invitational sets a tighter benchmark for developed cars. Two long straights cross the salt basin before a fast return.", circuitID: "dry-lake-south",
            reward: 2870, targetTime: 137.85, reputation: 55)
    }

    private static func atlasWorksTimeAttack() -> AlloyRace {
        AlloyRace(id: "atlas-works-time-attack", name: "Atlas Works Time Attack",
            detail: "Club timing is open to road cars. A narrow industrial loop threads a line of loading bays.", circuitID: "atlas-works",
            reward: 2110, targetTime: 105.34, reputation: 36)
    }

    private static func atlasWorksEliteTrial() -> AlloyRace {
        AlloyRace(id: "atlas-works-elite-trial", name: "Atlas Works Elite Trial",
            detail: "The invitational sets a tighter benchmark for developed cars. A narrow industrial loop threads a line of loading bays.", circuitID: "atlas-works",
            reward: 2960, targetTime: 94.04, reputation: 58)
    }

    private static func crescentValeOpenTrophy() -> AlloyRace {
        AlloyRace(id: "crescent-vale-open-trophy", name: "Crescent Vale Open Trophy",
            detail: "Club timing is open to road cars. Long, climbing sweepers demand a settled rear axle.", circuitID: "crescent-vale",
            reward: 2200, targetTime: 127.1, reputation: 39)
    }

    private static func crescentValeChampionsRun() -> AlloyRace {
        AlloyRace(id: "crescent-vale-champions-run", name: "Crescent Vale Champions Run",
            detail: "The invitational sets a tighter benchmark for developed cars. Long, climbing sweepers demand a settled rear axle.", circuitID: "crescent-vale",
            reward: 3050, targetTime: 113.46, reputation: 61)
    }

    private static func beaconPointDriversCup() -> AlloyRace {
        AlloyRace(id: "beacon-point-drivers-cup", name: "Beacon Point Drivers Cup",
            detail: "Club timing is open to road cars. A windy coastal road runs out to the old lighthouse.", circuitID: "beacon-point",
            reward: 2290, targetTime: 101.57, reputation: 42)
    }

    private static func beaconPointGoldInvitational() -> AlloyRace {
        AlloyRace(id: "beacon-point-gold-invitational", name: "Beacon Point Gold Invitational",
            detail: "The invitational sets a tighter benchmark for developed cars. A windy coastal road runs out to the old lighthouse.", circuitID: "beacon-point",
            reward: 3140, targetTime: 90.71, reputation: 64)
    }

    private static func wisteriaHillClubTrial() -> AlloyRace {
        AlloyRace(id: "wisteria-hill-club-trial", name: "Wisteria Hill Club Trial",
            detail: "Club timing is open to road cars. A sequence of uphill hairpins passes stone-walled gardens.", circuitID: "wisteria-hill",
            reward: 2380, targetTime: 88.38, reputation: 45)
    }

    private static func wisteriaHillMastersCup() -> AlloyRace {
        AlloyRace(id: "wisteria-hill-masters-cup", name: "Wisteria Hill Masters Cup",
            detail: "The invitational sets a tighter benchmark for developed cars. A sequence of uphill hairpins passes stone-walled gardens.", circuitID: "wisteria-hill",
            reward: 3230, targetTime: 79.06, reputation: 67)
    }

    private static func palisadeDriveClubSprint() -> AlloyRace {
        AlloyRace(id: "palisade-drive-club-sprint", name: "Palisade Drive Club Sprint",
            detail: "Club timing is open to road cars. A long exposed ridge rewards stability across successive crests.", circuitID: "palisade-drive",
            reward: 2470, targetTime: 150.3, reputation: 48)
    }

    private static func palisadeDriveProChallenge() -> AlloyRace {
        AlloyRace(id: "palisade-drive-pro-challenge", name: "Palisade Drive Pro Challenge",
            detail: "The invitational sets a tighter benchmark for developed cars. A long exposed ridge rewards stability across successive crests.", circuitID: "palisade-drive",
            reward: 3320, targetTime: 134.47, reputation: 70)
    }

    private static func marshGatePaddockCup() -> AlloyRace {
        AlloyRace(id: "marsh-gate-paddock-cup", name: "Marsh Gate Paddock Cup",
            detail: "Club timing is open to road cars. A low-lying service road has damp seams at corner exits.", circuitID: "marsh-gate",
            reward: 2560, targetTime: 94.25, reputation: 51)
    }

    private static func marshGateApexTrophy() -> AlloyRace {
        AlloyRace(id: "marsh-gate-apex-trophy", name: "Marsh Gate Apex Trophy",
            detail: "The invitational sets a tighter benchmark for developed cars. A low-lying service road has damp seams at corner exits.", circuitID: "marsh-gate",
            reward: 3410, targetTime: 84.35, reputation: 73)
    }

    private static func granarySprintTimeAttack() -> AlloyRace {
        AlloyRace(id: "granary-sprint-time-attack", name: "Granary Sprint Time Attack",
            detail: "Club timing is open to road cars. Three squared-off corners connect two narrow yard straights.", circuitID: "granary-sprint",
            reward: 2650, targetTime: 59.86, reputation: 54)
    }

    private static func granarySprintEliteTrial() -> AlloyRace {
        AlloyRace(id: "granary-sprint-elite-trial", name: "Granary Sprint Elite Trial",
            detail: "The invitational sets a tighter benchmark for developed cars. Three squared-off corners connect two narrow yard straights.", circuitID: "granary-sprint",
            reward: 3500, targetTime: 53.61, reputation: 76)
    }

    private static func bluewaterBowlOpenTrophy() -> AlloyRace {
        AlloyRace(id: "bluewater-bowl-open-trophy", name: "Bluewater Bowl Open Trophy",
            detail: "Club timing is open to road cars. Banked, constant-radius bends keep speeds high beside the lake.", circuitID: "bluewater-bowl",
            reward: 2740, targetTime: 107.38, reputation: 57)
    }

    private static func bluewaterBowlChampionsRun() -> AlloyRace {
        AlloyRace(id: "bluewater-bowl-champions-run", name: "Bluewater Bowl Champions Run",
            detail: "The invitational sets a tighter benchmark for developed cars. Banked, constant-radius bends keep speeds high beside the lake.", circuitID: "bluewater-bowl",
            reward: 3590, targetTime: 96.14, reputation: 79)
    }

    private static func copperBridgeDriversCup() -> AlloyRace {
        AlloyRace(id: "copper-bridge-drivers-cup", name: "Copper Bridge Drivers Cup",
            detail: "Club timing is open to road cars. Expansion joints break up a tight pair of bridge approaches.", circuitID: "copper-bridge",
            reward: 2830, targetTime: 94.8, reputation: 60)
    }

    private static func copperBridgeGoldInvitational() -> AlloyRace {
        AlloyRace(id: "copper-bridge-gold-invitational", name: "Copper Bridge Gold Invitational",
            detail: "The invitational sets a tighter benchmark for developed cars. Expansion joints break up a tight pair of bridge approaches.", circuitID: "copper-bridge",
            reward: 3680, targetTime: 85.0, reputation: 82)
    }

    private static func highfieldGPClubTrial() -> AlloyRace {
        AlloyRace(id: "highfield-gp-club-trial", name: "Highfield GP Club Trial",
            detail: "Club timing is open to road cars. A full-length club venue with three distinct technical sectors.", circuitID: "highfield-gp",
            reward: 2920, targetTime: 150.2, reputation: 63)
    }

    private static func highfieldGPMastersCup() -> AlloyRace {
        AlloyRace(id: "highfield-gp-masters-cup", name: "Highfield GP Masters Cup",
            detail: "The invitational sets a tighter benchmark for developed cars. A full-length club venue with three distinct technical sectors.", circuitID: "highfield-gp",
            reward: 3770, targetTime: 134.76, reputation: 85)
    }

    private static func marketSwitchClubSprint() -> AlloyRace {
        AlloyRace(id: "market-switch-club-sprint", name: "Market Switch Club Sprint",
            detail: "Club timing is open to road cars. Short acceleration zones link the turns of a market district.", circuitID: "market-switch",
            reward: 3010, targetTime: 74.17, reputation: 66)
    }

    private static func marketSwitchProChallenge() -> AlloyRace {
        AlloyRace(id: "market-switch-pro-challenge", name: "Market Switch Pro Challenge",
            detail: "The invitational sets a tighter benchmark for developed cars. Short acceleration zones link the turns of a market district.", circuitID: "market-switch",
            reward: 3860, targetTime: 66.61, reputation: 88)
    }

    private static func basaltRunPaddockCup() -> AlloyRace {
        AlloyRace(id: "basalt-run-paddock-cup", name: "Basalt Run Paddock Cup",
            detail: "Club timing is open to road cars. A narrow volcanic plateau road alternates rough and smooth tarmac.", circuitID: "basalt-run",
            reward: 3100, targetTime: 133.34, reputation: 69)
    }

    private static func basaltRunApexTrophy() -> AlloyRace {
        AlloyRace(id: "basalt-run-apex-trophy", name: "Basalt Run Apex Trophy",
            detail: "The invitational sets a tighter benchmark for developed cars. A narrow volcanic plateau road alternates rough and smooth tarmac.", circuitID: "basalt-run",
            reward: 3950, targetTime: 119.71, reputation: 91)
    }

    private static func aerodromeEastTimeAttack() -> AlloyRace {
        AlloyRace(id: "aerodrome-east-time-attack", name: "Aerodrome East Time Attack",
            detail: "Club timing is open to road cars. A former taxiway connects two long high-speed sections.", circuitID: "aerodrome-east",
            reward: 3190, targetTime: 120.88, reputation: 72)
    }

    private static func aerodromeEastEliteTrial() -> AlloyRace {
        AlloyRace(id: "aerodrome-east-elite-trial", name: "Aerodrome East Elite Trial",
            detail: "The invitational sets a tighter benchmark for developed cars. A former taxiway connects two long high-speed sections.", circuitID: "aerodrome-east",
            reward: 4040, targetTime: 108.5, reputation: 94)
    }

    private static func sparrowBankOpenTrophy() -> AlloyRace {
        AlloyRace(id: "sparrow-bank-open-trophy", name: "Sparrow Bank Open Trophy",
            detail: "Club timing is open to road cars. A flowing riverside loop ends with a tight decreasing-radius turn.", circuitID: "sparrow-bank",
            reward: 3280, targetTime: 75.36, reputation: 75)
    }

    private static func sparrowBankChampionsRun() -> AlloyRace {
        AlloyRace(id: "sparrow-bank-champions-run", name: "Sparrow Bank Champions Run",
            detail: "The invitational sets a tighter benchmark for developed cars. A flowing riverside loop ends with a tight decreasing-radius turn.", circuitID: "sparrow-bank",
            reward: 4130, targetTime: 67.74, reputation: 97)
    }

    private static func larchCrestDriversCup() -> AlloyRace {
        AlloyRace(id: "larch-crest-drivers-cup", name: "Larch Crest Drivers Cup",
            detail: "Club timing is open to road cars. A wooded summit road hides the apex behind each crest.", circuitID: "larch-crest",
            reward: 3370, targetTime: 116.78, reputation: 78)
    }

    private static func larchCrestGoldInvitational() -> AlloyRace {
        AlloyRace(id: "larch-crest-gold-invitational", name: "Larch Crest Gold Invitational",
            detail: "The invitational sets a tighter benchmark for developed cars. A wooded summit road hides the apex behind each crest.", circuitID: "larch-crest",
            reward: 4220, targetTime: 105.06, reputation: 100)
    }

    private static func reservoirRingClubTrial() -> AlloyRace {
        AlloyRace(id: "reservoir-ring-club-trial", name: "Reservoir Ring Club Trial",
            detail: "Club timing is open to road cars. A fast maintenance road follows the edge of a reservoir.", circuitID: "reservoir-ring",
            reward: 3460, targetTime: 137.11, reputation: 81)
    }

    private static func reservoirRingMastersCup() -> AlloyRace {
        AlloyRace(id: "reservoir-ring-masters-cup", name: "Reservoir Ring Masters Cup",
            detail: "The invitational sets a tighter benchmark for developed cars. A fast maintenance road follows the edge of a reservoir.", circuitID: "reservoir-ring",
            reward: 4310, targetTime: 123.31, reputation: 103)
    }

    private static func thunderMillClubSprint() -> AlloyRace {
        AlloyRace(id: "thunder-mill-club-sprint", name: "Thunder Mill Club Sprint",
            detail: "Club timing is open to road cars. A narrow mill-race crossing separates two sets of linked bends.", circuitID: "thunder-mill",
            reward: 3550, targetTime: 96.45, reputation: 84)
    }

    private static func thunderMillProChallenge() -> AlloyRace {
        AlloyRace(id: "thunder-mill-pro-challenge", name: "Thunder Mill Pro Challenge",
            detail: "The invitational sets a tighter benchmark for developed cars. A narrow mill-race crossing separates two sets of linked bends.", circuitID: "thunder-mill",
            reward: 4400, targetTime: 86.85, reputation: 106)
    }

    private static func orchardLanePaddockCup() -> AlloyRace {
        AlloyRace(id: "orchard-lane-paddock-cup", name: "Orchard Lane Paddock Cup",
            detail: "Club timing is open to road cars. Short straights pass between a line of trees and stone walls.", circuitID: "orchard-lane",
            reward: 3640, targetTime: 76.09, reputation: 87)
    }

    private static func orchardLaneApexTrophy() -> AlloyRace {
        AlloyRace(id: "orchard-lane-apex-trophy", name: "Orchard Lane Apex Trophy",
            detail: "The invitational sets a tighter benchmark for developed cars. Short straights pass between a line of trees and stone walls.", circuitID: "orchard-lane",
            reward: 4490, targetTime: 68.56, reputation: 109)
    }

    private static func asterDownsTimeAttack() -> AlloyRace {
        AlloyRace(id: "aster-downs-time-attack", name: "Aster Downs Time Attack",
            detail: "Club timing is open to road cars. An open grassland circuit mixes constant-radius and tightening turns.", circuitID: "aster-downs",
            reward: 3730, targetTime: 133.1, reputation: 90)
    }

    private static func asterDownsEliteTrial() -> AlloyRace {
        AlloyRace(id: "aster-downs-elite-trial", name: "Aster Downs Elite Trial",
            detail: "The invitational sets a tighter benchmark for developed cars. An open grassland circuit mixes constant-radius and tightening turns.", circuitID: "aster-downs",
            reward: 4580, targetTime: 119.93, reputation: 112)
    }

    private static func silverViaductOpenTrophy() -> AlloyRace {
        AlloyRace(id: "silver-viaduct-open-trophy", name: "Silver Viaduct Open Trophy",
            detail: "Club timing is open to road cars. A long bridge deck gives way to a twisting descent.", circuitID: "silver-viaduct",
            reward: 3820, targetTime: 116.05, reputation: 93)
    }

    private static func silverViaductChampionsRun() -> AlloyRace {
        AlloyRace(id: "silver-viaduct-champions-run", name: "Silver Viaduct Champions Run",
            detail: "The invitational sets a tighter benchmark for developed cars. A long bridge deck gives way to a twisting descent.", circuitID: "silver-viaduct",
            reward: 4670, targetTime: 104.64, reputation: 115)
    }

    private static func relaySummitDriversCup() -> AlloyRace {
        AlloyRace(id: "relay-summit-drivers-cup", name: "Relay Summit Drivers Cup",
            detail: "Club timing is open to road cars. A difficult climb ends at the summit communications station.", circuitID: "relay-summit",
            reward: 3910, targetTime: 154.87, reputation: 96)
    }

    private static func relaySummitGoldInvitational() -> AlloyRace {
        AlloyRace(id: "relay-summit-gold-invitational", name: "Relay Summit Gold Invitational",
            detail: "The invitational sets a tighter benchmark for developed cars. A difficult climb ends at the summit communications station.", circuitID: "relay-summit",
            reward: 4760, targetTime: 139.75, reputation: 118)
    }

    private static func grandCanalClubTrial() -> AlloyRace {
        AlloyRace(id: "grand-canal-club-trial", name: "Grand Canal Club Trial",
            detail: "Club timing is open to road cars. A long canal road turns through a succession of lock gates.", circuitID: "grand-canal",
            reward: 4000, targetTime: 152.38, reputation: 99)
    }

    private static func grandCanalMastersCup() -> AlloyRace {
        AlloyRace(id: "grand-canal-masters-cup", name: "Grand Canal Masters Cup",
            detail: "The invitational sets a tighter benchmark for developed cars. A long canal road turns through a succession of lock gates.", circuitID: "grand-canal",
            reward: 4850, targetTime: 137.51, reputation: 121)
    }

}
