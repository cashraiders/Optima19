import Foundation

enum AlloyFacilityPlans {
    static let all: [AlloyUpgrade] = [
        secondWorkLift(), tradeAccount(), timingBeacon(), detailingBench(),
        expandedMezzanine(), bulkOrdering(), sectorTiming(), paintBooth(),
        fabricationAnnex(), distributorTerms(), dataAcquisition(), lightingRig(),
        storageHangar(), worksSupplyLine(), engineeringConsole(), presentationStudio(),
    ]

    private static func secondWorkLift() -> AlloyUpgrade {
        AlloyUpgrade(id: "second-work-lift", name: "Second Work Lift",
            detail: "Adds two personal project spaces in the workshop.", price: 1500, level: 1, facility: .lift)
    }

    private static func tradeAccount() -> AlloyUpgrade {
        AlloyUpgrade(id: "trade-account", name: "Trade Account",
            detail: "Reduces the price of new parts by 4%.", price: 1625, level: 1, facility: .supply)
    }

    private static func timingBeacon() -> AlloyUpgrade {
        AlloyUpgrade(id: "timing-beacon", name: "Timing Beacon",
            detail: "Adds 35 credits to the fee for every completed track session.", price: 1750, level: 1, facility: .telemetry)
    }

    private static func detailingBench() -> AlloyUpgrade {
        AlloyUpgrade(id: "detailing-bench", name: "Detailing Bench",
            detail: "Adds two presentation points at every exhibition.", price: 1875, level: 1, facility: .studio)
    }

    private static func expandedMezzanine() -> AlloyUpgrade {
        AlloyUpgrade(id: "expanded-mezzanine", name: "Expanded Mezzanine",
            detail: "Makes room for two more personal project cars.", price: 6000, level: 2, facility: .lift)
    }

    private static func bulkOrdering() -> AlloyUpgrade {
        AlloyUpgrade(id: "bulk-ordering", name: "Bulk Ordering",
            detail: "Raises the new-parts discount to 8%.", price: 6125, level: 2, facility: .supply)
    }

    private static func sectorTiming() -> AlloyUpgrade {
        AlloyUpgrade(id: "sector-timing", name: "Sector Timing",
            detail: "Increases the track session bonus to 70 credits.", price: 6250, level: 2, facility: .telemetry)
    }

    private static func paintBooth() -> AlloyUpgrade {
        AlloyUpgrade(id: "paint-booth", name: "Paint Booth",
            detail: "Raises the exhibition presentation bonus to four points.", price: 6375, level: 2, facility: .studio)
    }

    private static func fabricationAnnex() -> AlloyUpgrade {
        AlloyUpgrade(id: "fabrication-annex", name: "Fabrication Annex",
            detail: "Adds two project bays alongside the fabrication area.", price: 13500, level: 3, facility: .lift)
    }

    private static func distributorTerms() -> AlloyUpgrade {
        AlloyUpgrade(id: "distributor-terms", name: "Distributor Terms",
            detail: "Raises the new-parts discount to 12%.", price: 13625, level: 3, facility: .supply)
    }

    private static func dataAcquisition() -> AlloyUpgrade {
        AlloyUpgrade(id: "data-acquisition", name: "Data Acquisition",
            detail: "Increases the track session bonus to 105 credits.", price: 13750, level: 3, facility: .telemetry)
    }

    private static func lightingRig() -> AlloyUpgrade {
        AlloyUpgrade(id: "lighting-rig", name: "Lighting Rig",
            detail: "Raises the exhibition presentation bonus to six points.", price: 13875, level: 3, facility: .studio)
    }

    private static func storageHangar() -> AlloyUpgrade {
        AlloyUpgrade(id: "storage-hangar", name: "Storage Hangar",
            detail: "Provides two additional spaces for long-term builds.", price: 24000, level: 4, facility: .lift)
    }

    private static func worksSupplyLine() -> AlloyUpgrade {
        AlloyUpgrade(id: "works-supply-line", name: "Works Supply Line",
            detail: "Raises the new-parts discount to 16%.", price: 24125, level: 4, facility: .supply)
    }

    private static func engineeringConsole() -> AlloyUpgrade {
        AlloyUpgrade(id: "engineering-console", name: "Engineering Console",
            detail: "Increases the track session bonus to 140 credits.", price: 24250, level: 4, facility: .telemetry)
    }

    private static func presentationStudio() -> AlloyUpgrade {
        AlloyUpgrade(id: "presentation-studio", name: "Presentation Studio",
            detail: "Raises the exhibition presentation bonus to eight points.", price: 24375, level: 4, facility: .studio)
    }

}
