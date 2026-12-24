import Foundation

enum AlloySuspensionStock {
    static let all: [AlloyPart] = [
        streetCoilovers(), touringDampers(), loweringSprings(), sportMonotubes(),
        adjustableLinks(), frontCamberKit(), rearTractionArms(), fastRoadPackage(),
        rallyTravelKit(), helperSpringSet(), rollCenterKit(), clubSpecDampers(),
        splitRateSprings(), casterTopMounts(), circuitCoilovers(), bridgeLinkSet(),
        twoWayReservoirs(), risingRateRockers(), hillclimbSprings(), crossweightKit(),
        enduranceValving(), remoteReservoirs(), pillowBallSet(), inboardPushrods(),
        worksThreeWay(),
    ]

    private static func streetCoilovers() -> AlloyPart {
        AlloyPart(id: "street-coilovers", name: "Street Coilovers",
            detail: "Adjustable spring perches tighten body control without excess stiffness.", category: .suspension, price: 590, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 0, handling: 6, style: 0))
    }

    private static func touringDampers() -> AlloyPart {
        AlloyPart(id: "touring-dampers", name: "Touring Dampers",
            detail: "Progressive damping keeps the car settled through uneven corners.", category: .suspension, price: 640, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 0, handling: 7, style: 0))
    }

    private static func loweringSprings() -> AlloyPart {
        AlloyPart(id: "lowering-springs", name: "Lowering Springs",
            detail: "A modest ride-height drop reduces roll in quick transitions.", category: .suspension, price: 690, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 0, handling: 8, style: 0))
    }

    private static func sportMonotubes() -> AlloyPart {
        AlloyPart(id: "sport-monotubes", name: "Sport Monotubes",
            detail: "Firm rebound damping improves turn-in on smooth surfaces.", category: .suspension, price: 765, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 0, handling: 9, style: 0))
    }

    private static func adjustableLinks() -> AlloyPart {
        AlloyPart(id: "adjustable-links", name: "Adjustable Links",
            detail: "A revised rear toe curve helps the car rotate under trail braking.", category: .suspension, price: 840, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 0, handling: 10, style: 0))
    }

    private static func frontCamberKit() -> AlloyPart {
        AlloyPart(id: "front-camber-kit", name: "Front Camber Kit",
            detail: "Slotted top mounts improve the front contact patch mid-corner.", category: .suspension, price: 915, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 0, handling: 11, style: 1))
    }

    private static func rearTractionArms() -> AlloyPart {
        AlloyPart(id: "rear-traction-arms", name: "Rear Traction Arms",
            detail: "Stiffer rear links control toe as the suspension compresses.", category: .suspension, price: 1015, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 0, handling: 12, style: 1))
    }

    private static func fastRoadPackage() -> AlloyPart {
        AlloyPart(id: "fast-road-package", name: "Fast Road Package",
            detail: "Matched springs and dampers improve direction changes.", category: .suspension, price: 1090, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 1, handling: 13, style: 1))
    }

    private static func rallyTravelKit() -> AlloyPart {
        AlloyPart(id: "rally-travel-kit", name: "Rally Travel Kit",
            detail: "Longer damper travel keeps tires loaded over uneven pavement.", category: .suspension, price: 1190, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 1, handling: 14, style: 1))
    }

    private static func helperSpringSet() -> AlloyPart {
        AlloyPart(id: "helper-spring-set", name: "Helper Spring Set",
            detail: "A tender spring keeps the main spring seated over crests.", category: .suspension, price: 1290, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 1, handling: 15, style: 1))
    }

    private static func rollCenterKit() -> AlloyPart {
        AlloyPart(id: "roll-center-kit", name: "Roll Center Kit",
            detail: "Extended ball joints restore arm geometry at a lower ride height.", category: .suspension, price: 1415, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 1, handling: 16, style: 2))
    }

    private static func clubSpecDampers() -> AlloyPart {
        AlloyPart(id: "club-spec-dampers", name: "Club Spec Dampers",
            detail: "Serviceable dampers use a firm low-speed valving stack.", category: .suspension, price: 1515, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 1, handling: 17, style: 2))
    }

    private static func splitRateSprings() -> AlloyPart {
        AlloyPart(id: "split-rate-springs", name: "Split Rate Springs",
            detail: "A progressive spring stack supports the chassis on long sweepers.", category: .suspension, price: 1640, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 1, handling: 18, style: 2))
    }

    private static func casterTopMounts() -> AlloyPart {
        AlloyPart(id: "caster-top-mounts", name: "Caster Top Mounts",
            detail: "Offset plates add steering weight and high-speed stability.", category: .suspension, price: 1765, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 1, handling: 19, style: 2))
    }

    private static func circuitCoilovers() -> AlloyPart {
        AlloyPart(id: "circuit-coilovers", name: "Circuit Coilovers",
            detail: "Threaded dampers and linear springs sharpen track response.", category: .suspension, price: 1915, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 2, handling: 20, style: 2))
    }

    private static func bridgeLinkSet() -> AlloyPart {
        AlloyPart(id: "bridge-link-set", name: "Bridge Link Set",
            detail: "Boxed lateral links resist twist under corner loads.", category: .suspension, price: 2040, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 2, handling: 21, style: 3))
    }

    private static func twoWayReservoirs() -> AlloyPart {
        AlloyPart(id: "two-way-reservoirs", name: "Two Way Reservoirs",
            detail: "Separate bump and rebound adjusters isolate setup changes.", category: .suspension, price: 2190, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 2, handling: 22, style: 3))
    }

    private static func risingRateRockers() -> AlloyPart {
        AlloyPart(id: "rising-rate-rockers", name: "Rising Rate Rockers",
            detail: "A progressive wheel rate steadies the chassis over compressions.", category: .suspension, price: 2340, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 2, handling: 23, style: 3))
    }

    private static func hillclimbSprings() -> AlloyPart {
        AlloyPart(id: "hillclimb-springs", name: "Hillclimb Springs",
            detail: "Compliant front rates keep the tires in contact on rough grades.", category: .suspension, price: 2515, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 2, handling: 24, style: 3))
    }

    private static func crossweightKit() -> AlloyPart {
        AlloyPart(id: "crossweight-kit", name: "Crossweight Kit",
            detail: "Fine-thread perches allow accurate corner balancing.", category: .suspension, price: 2665, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 2, handling: 25, style: 3))
    }

    private static func enduranceValving() -> AlloyPart {
        AlloyPart(id: "endurance-valving", name: "Endurance Valving",
            detail: "Heat-stable fluid retains damping during repeated hard laps.", category: .suspension, price: 2840, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 2, handling: 26, style: 4))
    }

    private static func remoteReservoirs() -> AlloyPart {
        AlloyPart(id: "remote-reservoirs", name: "Remote Reservoirs",
            detail: "Remote oil reservoirs offer consistent damping in long sessions.", category: .suspension, price: 3015, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 3, handling: 27, style: 4))
    }

    private static func pillowBallSet() -> AlloyPart {
        AlloyPart(id: "pillow-ball-set", name: "Pillow Ball Set",
            detail: "Spherical joints replace compliant bushings for precise alignment.", category: .suspension, price: 3190, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 3, handling: 28, style: 4))
    }

    private static func inboardPushrods() -> AlloyPart {
        AlloyPart(id: "inboard-pushrods", name: "Inboard Pushrods",
            detail: "An inboard spring layout reduces unsprung mass at each corner.", category: .suspension, price: 3390, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 3, handling: 29, style: 4))
    }

    private static func worksThreeWay() -> AlloyPart {
        AlloyPart(id: "works-three-way", name: "Works Three Way",
            detail: "Independent high-speed damping gives the chassis fine control.", category: .suspension, price: 3590, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 3, handling: 30, style: 4))
    }

}
