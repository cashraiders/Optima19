import Foundation

enum AlloyWheelsStock {
    static let all: [AlloyPart] = [
        rallyFive(), meshSixteen(), touringDisc(), crosslaceAlloy(),
        streetSplitSix(), gravelRing(), stepLipMesh(), turbineSeventeen(),
        cupEight(), tarmacWhite(), flowFormFive(), trackDirectional(),
        aeroBlade(), forgedBasket(), streetSemiSlick(), trailSplitRim(),
        magnesiumTen(), rainlinePro(), sprintCenterlock(), enduroDoubleSix(),
        concaveMonoblock(), carbonBarrel(), drySprintSlick(), hillSpecSoft(),
        worksForgedNine(),
    ]

    private static func rallyFive() -> AlloyPart {
        AlloyPart(id: "rally-five", name: "Rally Five",
            detail: "A five-spoke alloy set with all-season sport tires.", category: .wheels, price: 550, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 6, handling: 0, style: 2))
    }

    private static func meshSixteen() -> AlloyPart {
        AlloyPart(id: "mesh-sixteen", name: "Mesh Sixteen",
            detail: "A small-diameter mesh wheel with a compliant sidewall.", category: .wheels, price: 600, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 7, handling: 0, style: 2))
    }

    private static func touringDisc() -> AlloyPart {
        AlloyPart(id: "touring-disc", name: "Touring Disc",
            detail: "A smooth aero face cuts drag on longer straights.", category: .wheels, price: 650, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 8, handling: 0, style: 2))
    }

    private static func crosslaceAlloy() -> AlloyPart {
        AlloyPart(id: "crosslace-alloy", name: "Crosslace Alloy",
            detail: "An open crosslace basket helps vent heat from the brakes.", category: .wheels, price: 725, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 9, handling: 0, style: 3))
    }

    private static func streetSplitSix() -> AlloyPart {
        AlloyPart(id: "street-split-six", name: "Street Split Six",
            detail: "Split spokes support a wider, grippier street tire.", category: .wheels, price: 800, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 10, handling: 0, style: 3))
    }

    private static func gravelRing() -> AlloyPart {
        AlloyPart(id: "gravel-ring", name: "Gravel Ring",
            detail: "A reinforced rim protects the bead on uneven surfaces.", category: .wheels, price: 875, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 11, handling: 0, style: 3))
    }

    private static func stepLipMesh() -> AlloyPart {
        AlloyPart(id: "step-lip-mesh", name: "Step Lip Mesh",
            detail: "A deep, stepped lip frames a broad section of rubber.", category: .wheels, price: 975, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 12, handling: 0, style: 4))
    }

    private static func turbineSeventeen() -> AlloyPart {
        AlloyPart(id: "turbine-seventeen", name: "Turbine Seventeen",
            detail: "Directional vanes move air past the front brake rotors.", category: .wheels, price: 1050, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 13, handling: 0, style: 4))
    }

    private static func cupEight() -> AlloyPart {
        AlloyPart(id: "cup-eight", name: "Cup Eight",
            detail: "Eight straight spokes combine lateral stiffness with low weight.", category: .wheels, price: 1150, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 14, handling: 1, style: 4))
    }

    private static func tarmacWhite() -> AlloyPart {
        AlloyPart(id: "tarmac-white", name: "Tarmac White",
            detail: "A sturdy rally wheel with a road-biased performance compound.", category: .wheels, price: 1250, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 15, handling: 1, style: 5))
    }

    private static func flowFormFive() -> AlloyPart {
        AlloyPart(id: "flow-form-five", name: "Flow Form Five",
            detail: "A flow-formed barrel reduces rotating weight.", category: .wheels, price: 1375, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 16, handling: 1, style: 5))
    }

    private static func trackDirectional() -> AlloyPart {
        AlloyPart(id: "track-directional", name: "Track Directional",
            detail: "A directional tread pattern clears standing water on edge.", category: .wheels, price: 1475, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 17, handling: 1, style: 5))
    }

    private static func aeroBlade() -> AlloyPart {
        AlloyPart(id: "aero-blade", name: "Aero Blade",
            detail: "Long aero blades smooth airflow across the wheel well.", category: .wheels, price: 1600, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 18, handling: 1, style: 6))
    }

    private static func forgedBasket() -> AlloyPart {
        AlloyPart(id: "forged-basket", name: "Forged Basket",
            detail: "A single forged core improves stiffness under heavy braking.", category: .wheels, price: 1725, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 19, handling: 1, style: 6))
    }

    private static func streetSemiSlick() -> AlloyPart {
        AlloyPart(id: "street-semi-slick", name: "Street Semi Slick",
            detail: "A track-day compound delivers high grip once warmed.", category: .wheels, price: 1875, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 20, handling: 1, style: 6))
    }

    private static func trailSplitRim() -> AlloyPart {
        AlloyPart(id: "trail-split-rim", name: "Trail Split Rim",
            detail: "A bolted outer rim can tolerate sharp surface changes.", category: .wheels, price: 2000, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 21, handling: 1, style: 7))
    }

    private static func magnesiumTen() -> AlloyPart {
        AlloyPart(id: "magnesium-ten", name: "Magnesium Ten",
            detail: "Thin magnesium spokes cut unsprung weight.", category: .wheels, price: 2150, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 22, handling: 2, style: 7))
    }

    private static func rainlinePro() -> AlloyPart {
        AlloyPart(id: "rainline-pro", name: "Rainline Pro",
            detail: "Deep channels shed water while preserving side grip.", category: .wheels, price: 2300, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 23, handling: 2, style: 7))
    }

    private static func sprintCenterlock() -> AlloyPart {
        AlloyPart(id: "sprint-centerlock", name: "Sprint Centerlock",
            detail: "A race centerlock hub supports a lightweight forged rim.", category: .wheels, price: 2475, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 24, handling: 2, style: 8))
    }

    private static func enduroDoubleSix() -> AlloyPart {
        AlloyPart(id: "enduro-double-six", name: "Enduro Double Six",
            detail: "Twelve broad spokes distribute load over long stints.", category: .wheels, price: 2625, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 25, handling: 2, style: 8))
    }

    private static func concaveMonoblock() -> AlloyPart {
        AlloyPart(id: "concave-monoblock", name: "Concave Monoblock",
            detail: "A deep concave face provides room for larger brake calipers.", category: .wheels, price: 2800, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 26, handling: 2, style: 8))
    }

    private static func carbonBarrel() -> AlloyPart {
        AlloyPart(id: "carbon-barrel", name: "Carbon Barrel",
            detail: "A carbon outer barrel lowers the inertia of a wide rear tire.", category: .wheels, price: 2975, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 27, handling: 2, style: 9))
    }

    private static func drySprintSlick() -> AlloyPart {
        AlloyPart(id: "dry-sprint-slick", name: "Dry Sprint Slick",
            detail: "A soft, treadless competition tire provides peak dry grip.", category: .wheels, price: 3150, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 28, handling: 2, style: 9))
    }

    private static func hillSpecSoft() -> AlloyPart {
        AlloyPart(id: "hill-spec-soft", name: "Hill Spec Soft",
            detail: "A quick-heating compound develops grip on short courses.", category: .wheels, price: 3350, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 29, handling: 2, style: 9))
    }

    private static func worksForgedNine() -> AlloyPart {
        AlloyPart(id: "works-forged-nine", name: "Works Forged Nine",
            detail: "A forged nine-spoke wheel carries the widest competition tires.", category: .wheels, price: 3550, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 30, handling: 3, style: 10))
    }

}
