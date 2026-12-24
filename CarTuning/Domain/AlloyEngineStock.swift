import Foundation

enum AlloyEngineStock {
    static let all: [AlloyPart] = [
        streetTwinCam(), crossflow16V(), lowPressureTurbo(), portedV6(),
        clubInlineSix(), velocityFour(), highRiseV8(), rotaryBridge(),
        twinScrollFour(), valleyCompressor(), billetStroker(), drySumpSix(),
        midrangeBoxer(), trackCrossplane(), shortStrokeR(), heritageTriple(),
        ironblockTurbo(), twinPlenumV6(), enduranceFive(), stageThreeBoxer(),
        sealedCupFour(), sprintV10(), twinTurboSix(), flatPlaneEight(),
        worksEnduranceV8(),
    ]

    private static func streetTwinCam() -> AlloyPart {
        AlloyPart(id: "street-twin-cam", name: "Street Twin Cam",
            detail: "A compact dual-cam four with sharper throttle response.", category: .engine, price: 800, paintHex: nil,
            stats: AlloyStats(power: 16, grip: 0, handling: 0, style: 0))
    }

    private static func crossflow16V() -> AlloyPart {
        AlloyPart(id: "crossflow-16v", name: "Crossflow 16V",
            detail: "A crossflow cylinder head and short runners favor quick recovery.", category: .engine, price: 850, paintHex: nil,
            stats: AlloyStats(power: 21, grip: 0, handling: 0, style: 0))
    }

    private static func lowPressureTurbo() -> AlloyPart {
        AlloyPart(id: "low-pressure-turbo", name: "Low-Pressure Turbo",
            detail: "A small turbo spools early for strong low-speed exits.", category: .engine, price: 900, paintHex: nil,
            stats: AlloyStats(power: 26, grip: 0, handling: 0, style: 0))
    }

    private static func portedV6() -> AlloyPart {
        AlloyPart(id: "ported-v6", name: "Ported V6",
            detail: "A smooth six with cleaned-up intake ports and a broad torque curve.", category: .engine, price: 975, paintHex: nil,
            stats: AlloyStats(power: 31, grip: 0, handling: 0, style: 0))
    }

    private static func clubInlineSix() -> AlloyPart {
        AlloyPart(id: "club-inline-six", name: "Club Inline Six",
            detail: "A naturally aspirated long-block with a revised oil pickup.", category: .engine, price: 1050, paintHex: nil,
            stats: AlloyStats(power: 36, grip: 0, handling: 0, style: 0))
    }

    private static func velocityFour() -> AlloyPart {
        AlloyPart(id: "velocity-four", name: "Velocity Four",
            detail: "Individual throttle bodies and a light flywheel reward clean shifts.", category: .engine, price: 1125, paintHex: nil,
            stats: AlloyStats(power: 41, grip: 0, handling: 0, style: 0))
    }

    private static func highRiseV8() -> AlloyPart {
        AlloyPart(id: "high-rise-v8", name: "High-Rise V8",
            detail: "A big-displacement swap tuned for immediate acceleration.", category: .engine, price: 1225, paintHex: nil,
            stats: AlloyStats(power: 46, grip: 0, handling: 0, style: 0))
    }

    private static func rotaryBridge() -> AlloyPart {
        AlloyPart(id: "rotary-bridge", name: "Rotary Bridge",
            detail: "A compact rotary assembly leaves more weight behind the front axle.", category: .engine, price: 1300, paintHex: nil,
            stats: AlloyStats(power: 51, grip: 0, handling: 0, style: 0))
    }

    private static func twinScrollFour() -> AlloyPart {
        AlloyPart(id: "twin-scroll-four", name: "Twin Scroll Four",
            detail: "A divided turbine housing improves boost response.", category: .engine, price: 1400, paintHex: nil,
            stats: AlloyStats(power: 56, grip: 0, handling: 1, style: 0))
    }

    private static func valleyCompressor() -> AlloyPart {
        AlloyPart(id: "valley-compressor", name: "Valley Compressor",
            detail: "A belt-driven supercharger supplies linear midrange power.", category: .engine, price: 1500, paintHex: nil,
            stats: AlloyStats(power: 61, grip: 0, handling: 1, style: 1))
    }

    private static func billetStroker() -> AlloyPart {
        AlloyPart(id: "billet-stroker", name: "Billet Stroker",
            detail: "A forged rotating assembly increases stroke and torque.", category: .engine, price: 1625, paintHex: nil,
            stats: AlloyStats(power: 66, grip: 0, handling: 1, style: 1))
    }

    private static func drySumpSix() -> AlloyPart {
        AlloyPart(id: "dry-sump-six", name: "Dry Sump Six",
            detail: "A scavenge pump keeps oil pressure steady through long corners.", category: .engine, price: 1725, paintHex: nil,
            stats: AlloyStats(power: 71, grip: 0, handling: 1, style: 1))
    }

    private static func midrangeBoxer() -> AlloyPart {
        AlloyPart(id: "midrange-boxer", name: "Midrange Boxer",
            detail: "A flat-four assembly lowers the car's center of gravity.", category: .engine, price: 1850, paintHex: nil,
            stats: AlloyStats(power: 76, grip: 0, handling: 1, style: 1))
    }

    private static func trackCrossplane() -> AlloyPart {
        AlloyPart(id: "track-crossplane", name: "Track Crossplane",
            detail: "A crossplane eight delivers a wide, tractable power band.", category: .engine, price: 1975, paintHex: nil,
            stats: AlloyStats(power: 81, grip: 0, handling: 1, style: 1))
    }

    private static func shortStrokeR() -> AlloyPart {
        AlloyPart(id: "short-stroke-r", name: "Short Stroke R",
            detail: "An oversquare race block trades low-end torque for high revs.", category: .engine, price: 2125, paintHex: nil,
            stats: AlloyStats(power: 86, grip: 0, handling: 1, style: 1))
    }

    private static func heritageTriple() -> AlloyPart {
        AlloyPart(id: "heritage-triple", name: "Heritage Triple",
            detail: "A light three-cylinder turbo with a compact charge cooler.", category: .engine, price: 2250, paintHex: nil,
            stats: AlloyStats(power: 91, grip: 0, handling: 1, style: 1))
    }

    private static func ironblockTurbo() -> AlloyPart {
        AlloyPart(id: "ironblock-turbo", name: "Ironblock Turbo",
            detail: "A reinforced long-block carries sustained boost on fast circuits.", category: .engine, price: 2400, paintHex: nil,
            stats: AlloyStats(power: 96, grip: 0, handling: 2, style: 1))
    }

    private static func twinPlenumV6() -> AlloyPart {
        AlloyPart(id: "twin-plenum-v6", name: "Twin Plenum V6",
            detail: "Dual plenums balance airflow across both banks.", category: .engine, price: 2550, paintHex: nil,
            stats: AlloyStats(power: 101, grip: 0, handling: 2, style: 1))
    }

    private static func enduranceFive() -> AlloyPart {
        AlloyPart(id: "endurance-five", name: "Endurance Five",
            detail: "A five-cylinder turbo with an oversized cooling package.", category: .engine, price: 2725, paintHex: nil,
            stats: AlloyStats(power: 106, grip: 0, handling: 2, style: 2))
    }

    private static func stageThreeBoxer() -> AlloyPart {
        AlloyPart(id: "stage-three-boxer", name: "Stage Three Boxer",
            detail: "A strengthened flat-four pairs forged rods with a larger intercooler.", category: .engine, price: 2875, paintHex: nil,
            stats: AlloyStats(power: 111, grip: 0, handling: 2, style: 2))
    }

    private static func sealedCupFour() -> AlloyPart {
        AlloyPart(id: "sealed-cup-four", name: "Sealed Cup Four",
            detail: "A blueprinted four with matched pistons and a close throttle map.", category: .engine, price: 3050, paintHex: nil,
            stats: AlloyStats(power: 116, grip: 0, handling: 2, style: 2))
    }

    private static func sprintV10() -> AlloyPart {
        AlloyPart(id: "sprint-v10", name: "Sprint V10",
            detail: "A short-stroke ten-cylinder unit with a sharp top-end response.", category: .engine, price: 3225, paintHex: nil,
            stats: AlloyStats(power: 121, grip: 0, handling: 2, style: 2))
    }

    private static func twinTurboSix() -> AlloyPart {
        AlloyPart(id: "twin-turbo-six", name: "Twin Turbo Six",
            detail: "A parallel turbo system supplies a broad plateau of torque.", category: .engine, price: 3400, paintHex: nil,
            stats: AlloyStats(power: 126, grip: 0, handling: 2, style: 2))
    }

    private static func flatPlaneEight() -> AlloyPart {
        AlloyPart(id: "flat-plane-eight", name: "Flat Plane Eight",
            detail: "A light crankshaft helps this race motor gain revs rapidly.", category: .engine, price: 3600, paintHex: nil,
            stats: AlloyStats(power: 131, grip: 0, handling: 2, style: 2))
    }

    private static func worksEnduranceV8() -> AlloyPart {
        AlloyPart(id: "works-endurance-v8", name: "Works Endurance V8",
            detail: "A dry-sump race eight built for repeated full-throttle laps.", category: .engine, price: 3800, paintHex: nil,
            stats: AlloyStats(power: 136, grip: 0, handling: 3, style: 2))
    }

}
