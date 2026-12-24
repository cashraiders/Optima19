import Foundation

enum AlloyPaintStock {
    static let all: [AlloyPart] = [
        signalAmber(), glacierSilver(), foundryRed(), juniperGreen(),
        porcelainWhite(), midnightInk(), transitYellow(), quarryBlue(),
        desertSand(), bordeauxPearl(), marinaTeal(), vaporGray(),
        copperEmber(), orchidHaze(), saffronGold(), harborNavy(),
        mossSatin(), chalkRose(), alpineMint(), liquidPewter(),
        cobaltFlash(), graphiteSmoke(), tangerineCandy(), iceIris(),
        auroraBronze(),
    ]

    private static func signalAmber() -> AlloyPart {
        AlloyPart(id: "signal-amber", name: "Signal Amber",
            detail: "A warm solid amber with a deep, polished clearcoat.", category: .paint, price: 350, paintHex: "E9A437",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 6))
    }

    private static func glacierSilver() -> AlloyPart {
        AlloyPart(id: "glacier-silver", name: "Glacier Silver",
            detail: "Fine aluminum flake gives the panels a cool, crisp finish.", category: .paint, price: 400, paintHex: "B5C0CB",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 7))
    }

    private static func foundryRed() -> AlloyPart {
        AlloyPart(id: "foundry-red", name: "Foundry Red",
            detail: "An oxide red inspired by old industrial enamel.", category: .paint, price: 450, paintHex: "A64C3E",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 8))
    }

    private static func juniperGreen() -> AlloyPart {
        AlloyPart(id: "juniper-green", name: "Juniper Green",
            detail: "A muted evergreen suited to softly curved bodywork.", category: .paint, price: 525, paintHex: "597766",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 9))
    }

    private static func porcelainWhite() -> AlloyPart {
        AlloyPart(id: "porcelain-white", name: "Porcelain White",
            detail: "A warm white solid with a glassy topcoat.", category: .paint, price: 600, paintHex: "E8E6DE",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 10))
    }

    private static func midnightInk() -> AlloyPart {
        AlloyPart(id: "midnight-ink", name: "Midnight Ink",
            detail: "A dark blue-black that opens up in direct light.", category: .paint, price: 675, paintHex: "343B4C",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 11))
    }

    private static func transitYellow() -> AlloyPart {
        AlloyPart(id: "transit-yellow", name: "Transit Yellow",
            detail: "A bold solid yellow with a slightly green undertone.", category: .paint, price: 775, paintHex: "D9BF45",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 12))
    }

    private static func quarryBlue() -> AlloyPart {
        AlloyPart(id: "quarry-blue", name: "Quarry Blue",
            detail: "A slate-blue metallic with a restrained sparkle.", category: .paint, price: 850, paintHex: "688399",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 13))
    }

    private static func desertSand() -> AlloyPart {
        AlloyPart(id: "desert-sand", name: "Desert Sand",
            detail: "A pale ochre finish inspired by long-distance rally cars.", category: .paint, price: 950, paintHex: "C4AD89",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 14))
    }

    private static func bordeauxPearl() -> AlloyPart {
        AlloyPart(id: "bordeaux-pearl", name: "Bordeaux Pearl",
            detail: "Burgundy pearl shifts from dried rose to deep violet.", category: .paint, price: 1050, paintHex: "804554",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 15))
    }

    private static func marinaTeal() -> AlloyPart {
        AlloyPart(id: "marina-teal", name: "Marina Teal",
            detail: "A blue-green metallic with bright, clear highlights.", category: .paint, price: 1175, paintHex: "468A89",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 16))
    }

    private static func vaporGray() -> AlloyPart {
        AlloyPart(id: "vapor-gray", name: "Vapor Gray",
            detail: "A neutral, fine-grain gray with a satin surface.", category: .paint, price: 1275, paintHex: "939DA4",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 17))
    }

    private static func copperEmber() -> AlloyPart {
        AlloyPart(id: "copper-ember", name: "Copper Ember",
            detail: "Copper-colored flake warms the panel edges under light.", category: .paint, price: 1400, paintHex: "B56E49",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 18))
    }

    private static func orchidHaze() -> AlloyPart {
        AlloyPart(id: "orchid-haze", name: "Orchid Haze",
            detail: "A soft violet pearl with a cool silver highlight.", category: .paint, price: 1525, paintHex: "AA89AA",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 19))
    }

    private static func saffronGold() -> AlloyPart {
        AlloyPart(id: "saffron-gold", name: "Saffron Gold",
            detail: "Transparent gold layers sit over a bright metallic base.", category: .paint, price: 1675, paintHex: "D8A34B",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 20))
    }

    private static func harborNavy() -> AlloyPart {
        AlloyPart(id: "harbor-navy", name: "Harbor Navy",
            detail: "A dense navy clearcoat creates long, dark reflections.", category: .paint, price: 1800, paintHex: "445F7E",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 21))
    }

    private static func mossSatin() -> AlloyPart {
        AlloyPart(id: "moss-satin", name: "Moss Satin",
            detail: "A low-sheen olive green softens sharp body lines.", category: .paint, price: 1950, paintHex: "849277",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 22))
    }

    private static func chalkRose() -> AlloyPart {
        AlloyPart(id: "chalk-rose", name: "Chalk Rose",
            detail: "A dusty rose solid inspired by archival color charts.", category: .paint, price: 2100, paintHex: "C6A4A0",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 23))
    }

    private static func alpineMint() -> AlloyPart {
        AlloyPart(id: "alpine-mint", name: "Alpine Mint",
            detail: "An airy mint finish sets off darker wheels and trim.", category: .paint, price: 2275, paintHex: "9DC1AD",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 24))
    }

    private static func liquidPewter() -> AlloyPart {
        AlloyPart(id: "liquid-pewter", name: "Liquid Pewter",
            detail: "Coarse pewter flake follows the contours of the body.", category: .paint, price: 2425, paintHex: "8E9098",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 25))
    }

    private static func cobaltFlash() -> AlloyPart {
        AlloyPart(id: "cobalt-flash", name: "Cobalt Flash",
            detail: "A vivid blue pearl with a bright electric highlight.", category: .paint, price: 2600, paintHex: "4269AA",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 26))
    }

    private static func graphiteSmoke() -> AlloyPart {
        AlloyPart(id: "graphite-smoke", name: "Graphite Smoke",
            detail: "A graphite base takes on a warm silver edge in sunlight.", category: .paint, price: 2775, paintHex: "575C61",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 27))
    }

    private static func tangerineCandy() -> AlloyPart {
        AlloyPart(id: "tangerine-candy", name: "Tangerine Candy",
            detail: "Translucent orange over gold produces a layered finish.", category: .paint, price: 2950, paintHex: "DE823B",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 28))
    }

    private static func iceIris() -> AlloyPart {
        AlloyPart(id: "ice-iris", name: "Ice Iris",
            detail: "Cool lavender pearl shifts toward silver at grazing angles.", category: .paint, price: 3150, paintHex: "AEAFC9",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 29))
    }

    private static func auroraBronze() -> AlloyPart {
        AlloyPart(id: "aurora-bronze", name: "Aurora Bronze",
            detail: "A bronze-to-honey pearl rewards smooth, broad surfaces.", category: .paint, price: 3350, paintHex: "AB8860",
            stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 30))
    }

}
