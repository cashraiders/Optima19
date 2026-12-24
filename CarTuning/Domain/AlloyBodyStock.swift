import Foundation

enum AlloyBodyStock {
    static let all: [AlloyPart] = [
        clubFrontLip(), ventedHood(), touringSkirts(), ducktailLid(),
        rearSpats(), boltOnFlares(), sportFascia(), louverPanel(),
        twinDeckWing(), rallyLightPod(), tuckedBumpers(), canardSet(),
        aeroMirrors(), flatFloorTray(), touringAirDam(), integratedArches(),
        venturiDiffuser(), splitterStays(), rivetlessWidebody(), enduranceNose(),
        carbonDeck(), longtailConversion(), swanNeckWing(), coachbuiltShell(),
        worksSilhouette(),
    ]

    private static func clubFrontLip() -> AlloyPart {
        AlloyPart(id: "club-front-lip", name: "Club Front Lip",
            detail: "A low-profile lip gives the nose a purposeful silhouette.", category: .body, price: 500, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 0, handling: 1, style: 7))
    }

    private static func ventedHood() -> AlloyPart {
        AlloyPart(id: "vented-hood", name: "Vented Hood",
            detail: "A narrow pair of vents draws heat from the engine bay.", category: .body, price: 550, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 0, handling: 1, style: 8))
    }

    private static func touringSkirts() -> AlloyPart {
        AlloyPart(id: "touring-skirts", name: "Touring Skirts",
            detail: "Slim lower sills visually connect the front and rear arches.", category: .body, price: 600, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 0, handling: 1, style: 9))
    }

    private static func ducktailLid() -> AlloyPart {
        AlloyPart(id: "ducktail-lid", name: "Ducktail Lid",
            detail: "A subtle tail kick caps the rear deck.", category: .body, price: 675, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 0, handling: 1, style: 10))
    }

    private static func rearSpats() -> AlloyPart {
        AlloyPart(id: "rear-spats", name: "Rear Spats",
            detail: "Small extensions tidy the rear wheel openings.", category: .body, price: 750, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 1, handling: 1, style: 11))
    }

    private static func boltOnFlares() -> AlloyPart {
        AlloyPart(id: "bolt-on-flares", name: "Bolt-On Flares",
            detail: "Exposed hardware frames a wider outer arch.", category: .body, price: 825, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 1, handling: 1, style: 12))
    }

    private static func sportFascia() -> AlloyPart {
        AlloyPart(id: "sport-fascia", name: "Sport Fascia",
            detail: "A deep central intake replaces the standard front fascia.", category: .body, price: 925, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 1, handling: 2, style: 13))
    }

    private static func louverPanel() -> AlloyPart {
        AlloyPart(id: "louver-panel", name: "Louver Panel",
            detail: "A louvered rear panel creates a period motorsport profile.", category: .body, price: 1000, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 1, handling: 2, style: 14))
    }

    private static func twinDeckWing() -> AlloyPart {
        AlloyPart(id: "twin-deck-wing", name: "Twin Deck Wing",
            detail: "A compact twin-plane spoiler adds a distinct rear outline.", category: .body, price: 1100, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 2, handling: 2, style: 15))
    }

    private static func rallyLightPod() -> AlloyPart {
        AlloyPart(id: "rally-light-pod", name: "Rally Light Pod",
            detail: "A removable four-lamp pod recalls a night-stage service setup.", category: .body, price: 1200, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 2, handling: 2, style: 16))
    }

    private static func tuckedBumpers() -> AlloyPart {
        AlloyPart(id: "tucked-bumpers", name: "Tucked Bumpers",
            detail: "Inset bumpers shorten the car's visual overhangs.", category: .body, price: 1325, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 2, handling: 2, style: 17))
    }

    private static func canardSet() -> AlloyPart {
        AlloyPart(id: "canard-set", name: "Canard Set",
            detail: "Small front winglets add a sharper profile at the nose.", category: .body, price: 1425, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 2, handling: 2, style: 18))
    }

    private static func aeroMirrors() -> AlloyPart {
        AlloyPart(id: "aero-mirrors", name: "Aero Mirrors",
            detail: "Compact teardrop mirrors give the greenhouse a slimmer outline.", category: .body, price: 1550, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 3, handling: 3, style: 19))
    }

    private static func flatFloorTray() -> AlloyPart {
        AlloyPart(id: "flat-floor-tray", name: "Flat Floor Tray",
            detail: "A sealed undertray guides air toward the rear exit.", category: .body, price: 1675, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 3, handling: 3, style: 20))
    }

    private static func touringAirDam() -> AlloyPart {
        AlloyPart(id: "touring-air-dam", name: "Touring Air Dam",
            detail: "A full-width air dam anchors the lower bumper line.", category: .body, price: 1825, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 3, handling: 3, style: 21))
    }

    private static func integratedArches() -> AlloyPart {
        AlloyPart(id: "integrated-arches", name: "Integrated Arches",
            detail: "Smooth arch extensions blend directly into the quarter panels.", category: .body, price: 1950, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 3, handling: 3, style: 22))
    }

    private static func venturiDiffuser() -> AlloyPart {
        AlloyPart(id: "venturi-diffuser", name: "Venturi Diffuser",
            detail: "Tall rear strakes draw air away from the floor.", category: .body, price: 2100, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 4, handling: 3, style: 23))
    }

    private static func splitterStays() -> AlloyPart {
        AlloyPart(id: "splitter-stays", name: "Splitter Stays",
            detail: "A braced front splitter maintains a constant working angle.", category: .body, price: 2250, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 4, handling: 3, style: 24))
    }

    private static func rivetlessWidebody() -> AlloyPart {
        AlloyPart(id: "rivetless-widebody", name: "Rivetless Widebody",
            detail: "Smooth, widened panels cover a flush wheel fitment.", category: .body, price: 2425, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 4, handling: 4, style: 25))
    }

    private static func enduranceNose() -> AlloyPart {
        AlloyPart(id: "endurance-nose", name: "Endurance Nose",
            detail: "A low nose houses cooling ducts and recessed lamps.", category: .body, price: 2575, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 4, handling: 4, style: 26))
    }

    private static func carbonDeck() -> AlloyPart {
        AlloyPart(id: "carbon-deck", name: "Carbon Deck",
            detail: "An exposed-weave deck panel reduces the mass over the rear.", category: .body, price: 2750, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 5, handling: 4, style: 27))
    }

    private static func longtailConversion() -> AlloyPart {
        AlloyPart(id: "longtail-conversion", name: "Longtail Conversion",
            detail: "An extended tail smooths the fastback silhouette.", category: .body, price: 2925, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 5, handling: 4, style: 28))
    }

    private static func swanNeckWing() -> AlloyPart {
        AlloyPart(id: "swan-neck-wing", name: "Swan Neck Wing",
            detail: "Top-mounted supports leave the underside of the wing clear.", category: .body, price: 3100, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 5, handling: 4, style: 29))
    }

    private static func coachbuiltShell() -> AlloyPart {
        AlloyPart(id: "coachbuilt-shell", name: "Coachbuilt Shell",
            detail: "Hand-formed exterior panels create a seamless body line.", category: .body, price: 3300, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 5, handling: 4, style: 30))
    }

    private static func worksSilhouette() -> AlloyPart {
        AlloyPart(id: "works-silhouette", name: "Works Silhouette",
            detail: "Flared quarters, vented wings, and a deep valance complete the body.", category: .body, price: 3500, paintHex: nil,
            stats: AlloyStats(power: 0, grip: 6, handling: 5, style: 31))
    }

}
