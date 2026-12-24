import Foundation

enum PrismBriefBook {
    static let all: [PrismBrief] = [
        firstStart(), shortShift(), docksideLaunch(),
        longStraight(), pitExit(), twinScrollTrial(),
        undercoverSix(), gridRestart(), ironBlockCup(),
        rollingStart(), flyingMile(), topEndTrophy(),
        baselineAlignment(), carParkSlalom(), wetRoundabout(),
        bridgeCompression(), swerveTest(), tarmacLadder(),
        roughSurface(), switchbackSchool(), rainLine(),
        loadedCorner(), damperLab(), shakedownFinal(),
        lipService(), ventStudy(), touringSill(),
        deckLine(), wideTrack(), archLanguage(),
        airflowStudy(), splitterStand(), clubDiffuser(),
        enduranceNose(), longtailDisplay(), silhouetteRoom(),
        signalPanel(), silverPlate(), oxideFinish(),
        forestBooth(), porcelainTest(), nightStand(),
        transitLivery(), blueHour(), sandGallery(),
        pearlChamber(), marinaStand(), alpineDetail(),
        firstScrutineering(), clubParcFerme(), midsummerPractice(),
        pitLanePass(), hillPractice(), openPaddock(),
        mixedSurfaceCup(), clocktowerHeat(), harborTrophy(),
        factoryColorsCup(), distanceSession(), finalScrutineering(),
        cityDeparture(), coastalTour(), sundayRally(),
        nightCrossing(), borderRun(), lakesideStop(),
        alpineTransit(), museumArrival(), expressCoach(),
        grandPromenade(), continentalRoute(), atelierTour(),
    ]

    static let index = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })

    private static func firstStart() -> PrismBrief {
        PrismBrief("First Start", "A club entrant needs a measurable power increase with the rest of the car untouched.",
                   series: .sprint, focus: .sprint, parts: ["street-twin-cam"],
                   rules: [.feature(.engine, 15), .gain(.power, 15), .stock(.suspension), .ceilingCount(1)])
    }

    private static func shortShift() -> PrismBrief {
        PrismBrief("Short Shift", "Build a quicker street car while keeping the original exterior and paint.",
                   series: .sprint, focus: .sprint, parts: ["low-pressure-turbo", "street-coilovers"],
                   rules: [.feature(.engine, 25), .gain(.power, 25), .lapGain("airport-west", 1), .fit(.suspension), .stock(.body), .floorCount(2)])
    }

    private static func docksideLaunch() -> PrismBrief {
        PrismBrief("Dockside Launch", "Match the new engine to a wheel package that can put the power down.",
                   series: .sprint, focus: .sprint, parts: ["ported-v6", "crosslace-alloy"],
                   rules: [.feature(.engine, 30), .gain(.power, 30), .fit(.wheels), .stock(.paint), .classLimit(.engine, 1025)])
    }

    private static func longStraight() -> PrismBrief {
        PrismBrief("Long Straight", "Preserve standard bodywork for a high-output runway session.",
                   series: .sprint, focus: .sprint, parts: ["twin-scroll-four", "touring-disc"],
                   rules: [.feature(.engine, 55), .gain(.power, 55), .fit(.wheels), .stock(.suspension), .ceilingCount(2)])
    }

    private static func pitExit() -> PrismBrief {
        PrismBrief("Pit Exit", "Prepare a drivetrain that recovers well between a pair of tight hairpins.",
                   series: .sprint, focus: .sprint, parts: ["high-rise-v8", "sport-monotubes", "touring-disc"],
                   rules: [.feature(.engine, 45), .gain(.power, 45), .fit(.suspension), .fit(.wheels), .stock(.body), .floorCount(3)])
    }

    private static func twinScrollTrial() -> PrismBrief {
        PrismBrief("Twin Scroll Trial", "The client wants a strong engine gain and a discreet factory finish.",
                   series: .sprint, focus: .sprint, parts: ["twin-scroll-four", "street-split-six"],
                   rules: [.feature(.engine, 55), .gain(.power, 55), .fit(.wheels), .stock(.paint), .classLimit(.engine, 1450)])
    }

    private static func undercoverSix() -> PrismBrief {
        PrismBrief("Undercover Six", "Keep the standard exterior while delivering a substantial increase under the hood.",
                   series: .sprint, focus: .sprint, parts: ["dry-sump-six", "lowering-springs"],
                   rules: [.feature(.engine, 70), .gain(.power, 70), .fit(.suspension), .stock(.wheels), .ceilingCount(2)])
    }

    private static func gridRestart() -> PrismBrief {
        PrismBrief("Grid Restart", "Match engine output to an upgraded chassis before the next restart.",
                   series: .sprint, focus: .sprint, parts: ["short-stroke-r", "fast-road-package", "step-lip-mesh"],
                   rules: [.feature(.engine, 85), .gain(.power, 85), .lapGain("airport-west", 1), .fit(.suspension), .fit(.wheels), .stock(.paint), .floorCount(3)])
    }

    private static func ironBlockCup() -> PrismBrief {
        PrismBrief("Iron Block Cup", "Keep the brief focused on the engine and limit supporting changes.",
                   series: .sprint, focus: .sprint, parts: ["ironblock-turbo"],
                   rules: [.feature(.engine, 95), .gain(.power, 95), .stock(.suspension), .classLimit(.engine, 2450)])
    }

    private static func rollingStart() -> PrismBrief {
        PrismBrief("Rolling Start", "Build a balanced response package for a rolling-start exhibition.",
                   series: .sprint, focus: .sprint, parts: ["twin-plenum-v6", "helper-spring-set", "cup-eight"],
                   rules: [.feature(.engine, 100), .gain(.power, 100), .fit(.suspension), .fit(.wheels), .stock(.paint), .ceilingCount(3)])
    }

    private static func flyingMile() -> PrismBrief {
        PrismBrief("Flying Mile", "The test team is chasing sustained pace on Airport West.",
                   series: .sprint, focus: .sprint, parts: ["sprint-v10", "sport-monotubes", "aero-blade"],
                   rules: [.feature(.engine, 120), .gain(.power, 120), .lapGain("airport-west", 1), .fit(.suspension), .fit(.wheels), .stock(.body), .floorCount(3)])
    }

    private static func topEndTrophy() -> PrismBrief {
        PrismBrief("Top End Trophy", "Pass the high-output inspection without exceeding the list-value cap.",
                   series: .sprint, focus: .sprint, parts: ["works-endurance-v8", "helper-spring-set", "street-semi-slick"],
                   rules: [.feature(.engine, 135), .gain(.power, 135), .fit(.suspension), .fit(.wheels), .stock(.paint), .classLimit(.engine, 3850)])
    }

    private static func baselineAlignment() -> PrismBrief {
        PrismBrief("Baseline Alignment", "Make a first suspension change and retain the standard engine.",
                   series: .chassis, focus: .handling, parts: ["street-coilovers"],
                   rules: [.ceiling(.power, 0), .feature(.suspension, 5), .gain(.handling, 5), .stock(.engine), .ceilingCount(1)])
    }

    private static func carParkSlalom() -> PrismBrief {
        PrismBrief("Car Park Slalom", "Improve the smaller of the grip and handling gains for tight cones.",
                   series: .chassis, focus: .handling, parts: ["touring-dampers", "mesh-sixteen"],
                   rules: [.feature(.suspension, 6), .paired(6), .balance(2), .fit(.wheels), .stock(.body), .floorCount(2)])
    }

    private static func wetRoundabout() -> PrismBrief {
        PrismBrief("Wet Roundabout", "Build traction for a low-speed club course without changing the engine.",
                   series: .chassis, focus: .handling, parts: ["touring-dampers", "crosslace-alloy"],
                   rules: [.feature(.suspension, 6), .paired(6), .balance(4), .fit(.wheels), .stock(.paint), .classLimit(.suspension, 690)])
    }

    private static func bridgeCompression() -> PrismBrief {
        PrismBrief("Bridge Compression", "Pair new dampers with wheel grip that supports the revised geometry.",
                   series: .chassis, focus: .handling, parts: ["adjustable-links", "street-split-six"],
                   rules: [.feature(.suspension, 9), .paired(9), .balance(2), .fit(.wheels), .stock(.engine), .ceilingCount(2)])
    }

    private static func swerveTest() -> PrismBrief {
        PrismBrief("Swerve Test", "A fleet inspector wants handling response from a nearly stock specification.",
                   series: .chassis, focus: .handling, parts: ["fast-road-package"],
                   rules: [.feature(.suspension, 12), .gain(.handling, 12), .stock(.engine), .floorCount(1)])
    }

    private static func tarmacLadder() -> PrismBrief {
        PrismBrief("Tarmac Ladder", "Reduce the gap between grip and handling gains for a technical course.",
                   series: .chassis, focus: .handling, parts: ["rally-travel-kit", "turbine-seventeen"],
                   rules: [.feature(.suspension, 13), .paired(13), .balance(2), .fit(.wheels), .stock(.paint), .classLimit(.suspension, 1240)])
    }

    private static func roughSurface() -> PrismBrief {
        PrismBrief("Rough Surface", "Prepare a two-system chassis package for an uneven test loop.",
                   series: .chassis, focus: .handling, parts: ["rally-travel-kit", "gravel-ring"],
                   rules: [.feature(.suspension, 13), .paired(11), .balance(4), .fit(.wheels), .stock(.engine), .ceilingCount(2)])
    }

    private static func switchbackSchool() -> PrismBrief {
        PrismBrief("Switchback School", "Support rapid direction changes with a balanced wheel and spring package.",
                   series: .chassis, focus: .handling, parts: ["club-spec-dampers", "flow-form-five"],
                   rules: [.feature(.suspension, 16), .paired(16), .balance(3), .fit(.wheels), .stock(.body), .floorCount(2)])
    }

    private static func rainLine() -> PrismBrief {
        PrismBrief("Rain Line", "Prioritize available grip for a slippery training session.",
                   series: .chassis, focus: .handling, parts: ["rear-traction-arms", "rainline-pro"],
                   rules: [.feature(.suspension, 11), .paired(13), .balance(11), .fit(.wheels), .stock(.paint), .classLimit(.suspension, 1065)])
    }

    private static func loadedCorner() -> PrismBrief {
        PrismBrief("Loaded Corner", "Prepare matched suspension and wheels for long, loaded bends.",
                   series: .chassis, focus: .handling, parts: ["bridge-link-set", "forged-basket"],
                   rules: [.feature(.suspension, 20), .paired(20), .balance(3), .fit(.wheels), .stock(.engine), .ceilingCount(2)])
    }

    private static func damperLab() -> PrismBrief {
        PrismBrief("Damper Lab", "Concentrate the build budget on a substantial handling increase.",
                   series: .chassis, focus: .handling, parts: ["endurance-valving"],
                   rules: [.feature(.suspension, 25), .gain(.handling, 25), .stock(.body), .floorCount(1)])
    }

    private static func shakedownFinal() -> PrismBrief {
        PrismBrief("Shakedown Final", "Demonstrate a fully developed chassis with its original powertrain.",
                   series: .chassis, focus: .handling, parts: ["works-three-way", "hill-spec-soft"],
                   rules: [.feature(.suspension, 29), .paired(31), .balance(2), .fit(.wheels), .stock(.paint), .classLimit(.suspension, 3640)])
    }

    private static func lipService() -> PrismBrief {
        PrismBrief("Lip Service", "Introduce a discreet front detail with an unchanged factory finish.",
                   series: .coach, focus: .showcase, parts: ["club-front-lip"],
                   rules: [.feature(.body, 6), .gain(.style, 6), .stock(.engine), .ceilingCount(1)])
    }

    private static func ventStudy() -> PrismBrief {
        PrismBrief("Vent Study", "The workshop needs an exterior prototype without touching the drivetrain.",
                   series: .coach, focus: .showcase, parts: ["vented-hood"],
                   rules: [.feature(.body, 7), .gain(.style, 7), .stock(.suspension), .floorCount(1)])
    }

    private static func touringSill() -> PrismBrief {
        PrismBrief("Touring Sill", "Combine a restrained body package with a coordinated wheel design.",
                   series: .coach, focus: .showcase, parts: ["touring-disc", "touring-skirts"],
                   rules: [.feature(.body, 8), .gain(.style, 10), .fit(.wheels), .stock(.paint), .classLimit(.body, 650)])
    }

    private static func deckLine() -> PrismBrief {
        PrismBrief("Deck Line", "Make the tail treatment the focal point of this visual study.",
                   series: .coach, focus: .showcase, parts: ["ducktail-lid", "glacier-silver"],
                   rules: [.feature(.body, 9), .gain(.style, 16), .fit(.paint), .stock(.engine), .ceilingCount(2)])
    }

    private static func wideTrack() -> PrismBrief {
        PrismBrief("Wide Track", "Fit a new exterior package and wheels within a small display budget.",
                   series: .coach, focus: .showcase, parts: ["street-split-six", "bolt-on-flares"],
                   rules: [.feature(.body, 11), .gain(.style, 14), .fit(.wheels), .stock(.suspension), .floorCount(2)])
    }

    private static func archLanguage() -> PrismBrief {
        PrismBrief("Arch Language", "Build a layered coachwork study with a cohesive final finish.",
                   series: .coach, focus: .showcase, parts: ["crosslace-alloy", "louver-panel", "juniper-green"],
                   rules: [.feature(.body, 13), .gain(.style, 25), .fit(.wheels), .fit(.paint), .stock(.suspension), .classLimit(.body, 1050)])
    }

    private static func airflowStudy() -> PrismBrief {
        PrismBrief("Airflow Study", "Develop the body package while the engine stays in factory specification.",
                   series: .coach, focus: .showcase, parts: ["flat-floor-tray"],
                   rules: [.feature(.body, 19), .gain(.style, 19), .stock(.wheels), .ceilingCount(1)])
    }

    private static func splitterStand() -> PrismBrief {
        PrismBrief("Splitter Stand", "Work around a visible aero treatment and keep supporting costs low.",
                   series: .coach, focus: .showcase, parts: ["street-split-six", "splitter-stays"],
                   rules: [.feature(.body, 23), .gain(.style, 26), .fit(.wheels), .stock(.suspension), .floorCount(2)])
    }

    private static func clubDiffuser() -> PrismBrief {
        PrismBrief("Club Diffuser", "Prepare a body-led exhibition build with a matching chassis stance.",
                   series: .coach, focus: .showcase, parts: ["fast-road-package", "venturi-diffuser"],
                   rules: [.feature(.body, 22), .gain(.style, 23), .fit(.suspension), .stock(.paint), .classLimit(.body, 2150)])
    }

    private static func enduranceNose() -> PrismBrief {
        PrismBrief("Endurance Nose", "The client wants a distinctive endurance profile and strong presentation.",
                   series: .coach, focus: .showcase, parts: ["tarmac-white", "endurance-nose", "transit-yellow"],
                   rules: [.feature(.body, 25), .gain(.style, 42), .fit(.wheels), .fit(.paint), .stock(.suspension), .ceilingCount(3)])
    }

    private static func longtailDisplay() -> PrismBrief {
        PrismBrief("Longtail Display", "Create a high-impact coachwork display without powertrain work.",
                   series: .coach, focus: .showcase, parts: ["step-lip-mesh", "longtail-conversion", "bordeaux-pearl"],
                   rules: [.feature(.body, 27), .gain(.style, 46), .fit(.wheels), .fit(.paint), .stock(.engine), .floorCount(3)])
    }

    private static func silhouetteRoom() -> PrismBrief {
        PrismBrief("Silhouette Room", "Show the full visual potential of a mature exterior build.",
                   series: .coach, focus: .showcase, parts: ["trail-split-rim", "works-silhouette", "liquid-pewter"],
                   rules: [.feature(.body, 30), .gain(.style, 62), .fit(.wheels), .fit(.paint), .stock(.suspension), .classLimit(.body, 3550)])
    }

    private static func signalPanel() -> PrismBrief {
        PrismBrief("Signal Panel", "Create a vivid finish for a compact promotional display.",
                   series: .paint, focus: .showcase, parts: ["signal-amber"],
                   rules: [.feature(.paint, 5), .family("Amber"), .lightAtLeast(51), .saturation(74), .stock(.engine), .ceilingCount(1)])
    }

    private static func silverPlate() -> PrismBrief {
        PrismBrief("Silver Plate", "Choose a light neutral finish for a precision detailing demonstration.",
                   series: .paint, focus: .showcase, parts: ["glacier-silver"],
                   rules: [.feature(.paint, 6), .family("Neutral"), .lightAtLeast(70), .stock(.suspension), .floorCount(1)])
    }

    private static func oxideFinish() -> PrismBrief {
        PrismBrief("Oxide Finish", "Bring a red workshop color to a largely original car.",
                   series: .paint, focus: .showcase, parts: ["foundry-red"],
                   rules: [.feature(.paint, 7), .family("Red"), .lightAtLeast(40), .saturation(40), .stock(.wheels), .classLimit(.paint, 500)])
    }

    private static func forestBooth() -> PrismBrief {
        PrismBrief("Forest Booth", "Present a green finish with a suitable level of color saturation.",
                   series: .paint, focus: .showcase, parts: ["juniper-green"],
                   rules: [.feature(.paint, 8), .family("Green"), .lightAtMost(45), .stock(.body), .ceilingCount(1)])
    }

    private static func porcelainTest() -> PrismBrief {
        PrismBrief("Porcelain Test", "Prepare a bright, neutral finish for the inspection lamps.",
                   series: .paint, focus: .showcase, parts: ["porcelain-white"],
                   rules: [.feature(.paint, 9), .family("Neutral"), .lightAtLeast(84), .stock(.engine), .floorCount(1)])
    }

    private static func nightStand() -> PrismBrief {
        PrismBrief("Night Stand", "Use a dark finish that reads clearly under the evening show lights.",
                   series: .paint, focus: .showcase, parts: ["midnight-ink"],
                   rules: [.feature(.paint, 10), .family("Blue"), .lightAtMost(29), .stock(.suspension), .classLimit(.paint, 725)])
    }

    private static func transitLivery() -> PrismBrief {
        PrismBrief("Transit Livery", "A yellow finish should be bright enough for a public transport exhibit.",
                   series: .paint, focus: .showcase, parts: ["transit-yellow"],
                   rules: [.feature(.paint, 11), .family("Yellow"), .lightAtLeast(51), .saturation(60), .stock(.wheels), .ceilingCount(1)])
    }

    private static func blueHour() -> PrismBrief {
        PrismBrief("Blue Hour", "Match the quiet blue color family requested by a touring client.",
                   series: .paint, focus: .showcase, parts: ["quarry-blue"],
                   rules: [.feature(.paint, 12), .family("Blue"), .lightAtLeast(45), .stock(.body), .floorCount(1)])
    }

    private static func sandGallery() -> PrismBrief {
        PrismBrief("Sand Gallery", "Pair an amber-toned finish with a subtle exterior feature.",
                   series: .paint, focus: .showcase, parts: ["touring-skirts", "desert-sand"],
                   rules: [.feature(.paint, 13), .family("Amber"), .lightAtLeast(60), .saturation(27), .fit(.body), .stock(.wheels), .classLimit(.paint, 1000)])
    }

    private static func pearlChamber() -> PrismBrief {
        PrismBrief("Pearl Chamber", "Coordinate deep red paint with a more expressive coachwork package.",
                   series: .paint, focus: .showcase, parts: ["bolt-on-flares", "bordeaux-pearl"],
                   rules: [.feature(.paint, 14), .family("Red"), .lightAtMost(43), .saturation(24), .fit(.body), .stock(.engine), .ceilingCount(2)])
    }

    private static func marinaStand() -> PrismBrief {
        PrismBrief("Marina Stand", "Prepare a teal finish for a waterfront display.",
                   series: .paint, focus: .showcase, parts: ["mesh-sixteen", "marina-teal"],
                   rules: [.feature(.paint, 15), .family("Teal"), .lightAtMost(45), .saturation(27), .fit(.wheels), .stock(.suspension), .floorCount(2)])
    }

    private static func alpineDetail() -> PrismBrief {
        PrismBrief("Alpine Detail", "Build a pale green display with upgraded wheels and a readable silhouette.",
                   series: .paint, focus: .showcase, parts: ["tarmac-white", "alpine-mint"],
                   rules: [.feature(.paint, 23), .family("Green"), .lightAtLeast(64), .fit(.wheels), .stock(.body), .classLimit(.paint, 2325)])
    }

    private static func firstScrutineering() -> PrismBrief {
        PrismBrief("First Scrutineering", "Present an entry-level track build with an affordable parts invoice.",
                   series: .club, focus: .circuit, parts: ["crossflow-16v", "rally-five"],
                   rules: [.feature(.engine, 20), .gain(.power, 20), .fit(.wheels), .stock(.suspension), .ceilingCount(2)])
    }

    private static func clubParcFerme() -> PrismBrief {
        PrismBrief("Club Parc Ferme", "Improve technical-course pace while retaining the factory color.",
                   series: .club, focus: .circuit, parts: ["lowering-springs", "touring-disc"],
                   rules: [.feature(.suspension, 7), .gain(.handling, 7), .lapGain("clocktower-mile", 1), .fit(.wheels), .stock(.body), .floorCount(2)])
    }

    private static func midsummerPractice() -> PrismBrief {
        PrismBrief("Midsummer Practice", "Give the track crew a mix of power and grip on a modest budget.",
                   series: .club, focus: .circuit, parts: ["club-inline-six", "street-split-six"],
                   rules: [.feature(.engine, 35), .gain(.power, 35), .fit(.wheels), .stock(.paint), .classLimit(.engine, 1100)])
    }

    private static func pitLanePass() -> PrismBrief {
        PrismBrief("Pit Lane Pass", "Upgrade three performance systems while exterior work stays minimal.",
                   series: .club, focus: .circuit, parts: ["ported-v6", "adjustable-links", "touring-disc"],
                   rules: [.feature(.engine, 30), .gain(.power, 30), .fit(.suspension), .fit(.wheels), .stock(.paint), .ceilingCount(3)])
    }

    private static func hillPractice() -> PrismBrief {
        PrismBrief("Hill Practice", "A hill-route entrant needs chassis support alongside the engine change.",
                   series: .club, focus: .circuit, parts: ["high-rise-v8", "rally-travel-kit", "gravel-ring"],
                   rules: [.feature(.engine, 45), .gain(.power, 45), .fit(.suspension), .fit(.wheels), .stock(.body), .floorCount(3)])
    }

    private static func openPaddock() -> PrismBrief {
        PrismBrief("Open Paddock", "Prepare a club car that can run sessions and stand on display.",
                   series: .club, focus: .circuit, parts: ["club-inline-six", "sport-monotubes", "crosslace-alloy", "vented-hood", "foundry-red"],
                   rules: [.feature(.engine, 35), .gain(.power, 35), .fit(.suspension), .fit(.wheels), .fit(.body), .fit(.paint), .classLimit(.engine, 1100)])
    }

    private static func mixedSurfaceCup() -> PrismBrief {
        PrismBrief("Mixed Surface Cup", "Preserve traction through technical sections with two coordinated upgrades.",
                   series: .club, focus: .circuit, parts: ["club-spec-dampers", "track-directional"],
                   rules: [.feature(.suspension, 16), .gain(.handling, 17), .fit(.wheels), .stock(.engine), .ceilingCount(2)])
    }

    private static func clocktowerHeat() -> PrismBrief {
        PrismBrief("Clocktower Heat", "Improve simulated Clocktower Mile pace while holding the build to its cap.",
                   series: .club, focus: .circuit, parts: ["billet-stroker", "fast-road-package", "cup-eight"],
                   rules: [.feature(.engine, 65), .gain(.power, 65), .lapGain("clocktower-mile", 1), .fit(.suspension), .fit(.wheels), .stock(.paint), .floorCount(3)])
    }

    private static func harborTrophy() -> PrismBrief {
        PrismBrief("Harbor Trophy", "Meet the track specification with power and chassis changes together.",
                   series: .club, focus: .circuit, parts: ["dry-sump-six", "helper-spring-set", "tarmac-white", "club-front-lip"],
                   rules: [.feature(.engine, 70), .gain(.power, 70), .fit(.suspension), .fit(.wheels), .fit(.body), .stock(.paint), .classLimit(.engine, 1775)])
    }

    private static func factoryColorsCup() -> PrismBrief {
        PrismBrief("Factory Colors Cup", "Keep the works paint in place while preparing a focused competition build.",
                   series: .club, focus: .circuit, parts: ["track-crossplane", "roll-center-kit", "forged-basket"],
                   rules: [.feature(.engine, 80), .gain(.power, 80), .fit(.suspension), .fit(.wheels), .stock(.paint), .ceilingCount(3)])
    }

    private static func distanceSession() -> PrismBrief {
        PrismBrief("Distance Session", "Use the budget across three performance systems for a repeatable lap.",
                   series: .club, focus: .circuit, parts: ["endurance-five", "circuit-coilovers", "street-semi-slick"],
                   rules: [.feature(.engine, 105), .gain(.power, 105), .lapGain("clocktower-mile", 1), .fit(.suspension), .fit(.wheels), .stock(.body), .floorCount(3)])
    }

    private static func finalScrutineering() -> PrismBrief {
        PrismBrief("Final Scrutineering", "Present a comprehensive competition specification that passes all inspections.",
                   series: .club, focus: .circuit, parts: ["sprint-v10", "rising-rate-rockers", "concave-monoblock", "flat-floor-tray", "glacier-silver"],
                   rules: [.feature(.engine, 120), .gain(.power, 120), .fit(.suspension), .fit(.wheels), .fit(.body), .fit(.paint), .classLimit(.engine, 3275)])
    }

    private static func cityDeparture() -> PrismBrief {
        PrismBrief("City Departure", "Freshen the everyday driving specification while leaving the body intact.",
                   series: .touring, focus: .touring, parts: ["crossflow-16v", "touring-dampers"],
                   rules: [.feature(.engine, 20), .gain(.power, 20), .fit(.suspension), .stock(.wheels), .ceilingCount(2)])
    }

    private static func coastalTour() -> PrismBrief {
        PrismBrief("Coastal Tour", "Balance handling and presentation for a coastal demonstration run.",
                   series: .touring, focus: .touring, parts: ["lowering-springs", "mesh-sixteen", "quarry-blue"],
                   rules: [.feature(.paint, 12), .gain(.style, 14), .fit(.suspension), .fit(.wheels), .stock(.body), .floorCount(3)])
    }

    private static func sundayRally() -> PrismBrief {
        PrismBrief("Sunday Rally", "Fit a small set of matched upgrades for a relaxed club outing.",
                   series: .touring, focus: .touring, parts: ["low-pressure-turbo", "touring-disc"],
                   rules: [.feature(.engine, 25), .gain(.power, 25), .fit(.wheels), .stock(.paint), .classLimit(.engine, 950)])
    }

    private static func nightCrossing() -> PrismBrief {
        PrismBrief("Night Crossing", "Combine a dark touring finish with a suitable chassis package.",
                   series: .touring, focus: .touring, parts: ["adjustable-links", "crosslace-alloy", "midnight-ink"],
                   rules: [.feature(.suspension, 9), .gain(.handling, 9), .fit(.wheels), .fit(.paint), .stock(.body), .ceilingCount(3)])
    }

    private static func borderRun() -> PrismBrief {
        PrismBrief("Border Run", "Prepare for the varied corners of a cross-country route.",
                   series: .touring, focus: .touring, parts: ["velocity-four", "rear-traction-arms", "street-split-six"],
                   rules: [.feature(.engine, 40), .gain(.power, 40), .fit(.suspension), .fit(.wheels), .stock(.body), .floorCount(3)])
    }

    private static func lakesideStop() -> PrismBrief {
        PrismBrief("Lakeside Stop", "Deliver an elegant finish and enough style for a stop at the concours.",
                   series: .touring, focus: .touring, parts: ["touring-disc", "rear-spats", "bordeaux-pearl"],
                   rules: [.feature(.paint, 14), .gain(.style, 27), .fit(.wheels), .fit(.body), .stock(.suspension), .classLimit(.paint, 1100)])
    }

    private static func alpineTransit() -> PrismBrief {
        PrismBrief("Alpine Transit", "Build a balanced chassis for a winding mountain road.",
                   series: .touring, focus: .touring, parts: ["helper-spring-set", "tarmac-white"],
                   rules: [.feature(.suspension, 14), .gain(.handling, 15), .fit(.wheels), .stock(.engine), .ceilingCount(2)])
    }

    private static func museumArrival() -> PrismBrief {
        PrismBrief("Museum Arrival", "Keep a factory engine under a period-inspired exterior specification.",
                   series: .touring, focus: .touring, parts: ["step-lip-mesh", "sport-fascia", "desert-sand"],
                   rules: [.feature(.wheels, 11), .gain(.grip, 12), .fit(.body), .fit(.paint), .stock(.suspension), .floorCount(3)])
    }

    private static func expressCoach() -> PrismBrief {
        PrismBrief("Express Coach", "Use a stronger engine without sacrificing grip on fast touring routes.",
                   series: .touring, focus: .touring, parts: ["dry-sump-six", "aero-blade"],
                   rules: [.feature(.engine, 70), .gain(.power, 70), .fit(.wheels), .stock(.paint), .classLimit(.engine, 1775)])
    }

    private static func grandPromenade() -> PrismBrief {
        PrismBrief("Grand Promenade", "Stage a coordinated build for a driving tour with a display finish.",
                   series: .touring, focus: .touring, parts: ["rotary-bridge", "front-camber-kit", "step-lip-mesh", "rear-spats", "quarry-blue"],
                   rules: [.feature(.engine, 50), .gain(.power, 50), .fit(.suspension), .fit(.wheels), .fit(.body), .fit(.paint), .ceilingCount(5)])
    }

    private static func continentalRoute() -> PrismBrief {
        PrismBrief("Continental Route", "Balance long-distance performance and visible coachwork within the price class.",
                   series: .touring, focus: .touring, parts: ["short-stroke-r", "club-spec-dampers", "aero-blade", "louver-panel", "desert-sand"],
                   rules: [.feature(.engine, 85), .gain(.power, 85), .fit(.suspension), .fit(.wheels), .fit(.body), .fit(.paint), .floorCount(5)])
    }

    private static func atelierTour() -> PrismBrief {
        PrismBrief("Atelier Tour", "Create a complete five-system flagship to finish the touring inspection series.",
                   series: .touring, focus: .touring, parts: ["stage-three-boxer", "rising-rate-rockers", "magnesium-ten", "rivetless-widebody", "cobalt-flash"],
                   rules: [.feature(.engine, 110), .gain(.power, 110), .fit(.suspension), .fit(.wheels), .fit(.body), .fit(.paint), .classLimit(.engine, 2925)])
    }
}
