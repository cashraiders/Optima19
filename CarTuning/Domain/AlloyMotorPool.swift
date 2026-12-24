import Foundation

enum AlloyMotorPool {
    static let all: [AlloyCar] = [
        kestrelRS(), asterSi(), strand240(), velaSprint(),
        orioleGT(), morrowS(), haldenLX(), petrelClub(),
        cinderV8(), lumaSix(), finch160(), aldenSport(),
        corbelR(), meridianSC(), arcwellST(), ternRallye(),
        flint300(), valeSpider(), dartlineGT(), nocturneLE(),
        rowanTS(), cairn18(), maris220(), vectoraSS(),
        emberAlto(), lindenV(), fennTarga(), sableTouring(),
        beaconRX(), gannetAero(), aquila16(), silvaL(),
        nerisSL(), osprey4S(), arcusTwin(), dovetailSE(),
        talonR4(), micaSix(), rillRS(), palmerLT(),
        codaGTS(), mistral28(), pacerTwin(), creweVeloce(),
        brambleSC(), faradayXR(), crescentR(), ravenportGT(),
    ]

    private static func kestrelRS() -> AlloyCar {
        AlloyCar(id: "kestrel-rs", name: "Kestrel RS",
            detail: "A short-wheelbase rear-drive coupe with a free-revving straight four.", year: 1994, bodyStyle: "Coupe",
            paintHex: "AFB8C0", price: 6400,
            stats: AlloyStats(power: 186, grip: 54, handling: 58, style: 49))
    }

    private static func asterSi() -> AlloyCar {
        AlloyCar(id: "aster-si", name: "Aster Si",
            detail: "A light, front-drive hatch that carries speed through tight corners.", year: 1997, bodyStyle: "Hatchback",
            paintHex: "A34435", price: 5300,
            stats: AlloyStats(power: 142, grip: 57, handling: 66, style: 43))
    }

    private static func strand240() -> AlloyCar {
        AlloyCar(id: "strand-240", name: "Strand 240",
            detail: "Long-roof utility with a stout five-cylinder engine and generous wheel arches.", year: 1989, bodyStyle: "Wagon",
            paintHex: "728675", price: 5800,
            stats: AlloyStats(power: 157, grip: 52, handling: 45, style: 56))
    }

    private static func velaSprint() -> AlloyCar {
        AlloyCar(id: "vela-sprint", name: "Vela Sprint",
            detail: "An open two-seater with quick steering and a low center of gravity.", year: 2001, bodyStyle: "Roadster",
            paintHex: "E9C681", price: 6400,
            stats: AlloyStats(power: 174, grip: 61, handling: 72, style: 51))
    }

    private static func orioleGT() -> AlloyCar {
        AlloyCar(id: "oriole-gt", name: "Oriole GT",
            detail: "A long-tailed grand tourer with a smooth, naturally aspirated six.", year: 1996, bodyStyle: "Fastback",
            paintHex: "5A748F", price: 7500,
            stats: AlloyStats(power: 218, grip: 56, handling: 54, style: 58))
    }

    private static func morrowS() -> AlloyCar {
        AlloyCar(id: "morrow-s", name: "Morrow S",
            detail: "A discreet four-door with a wide track and all-weather traction.", year: 2003, bodyStyle: "Sedan",
            paintHex: "666F80", price: 7100,
            stats: AlloyStats(power: 205, grip: 65, handling: 52, style: 47))
    }

    private static func haldenLX() -> AlloyCar {
        AlloyCar(id: "halden-lx", name: "Halden LX",
            detail: "A pillarless cruiser with unusually even front-to-rear weight.", year: 1991, bodyStyle: "Coupe",
            paintHex: "B29C78", price: 6400,
            stats: AlloyStats(power: 169, grip: 53, handling: 60, style: 63))
    }

    private static func petrelClub() -> AlloyCar {
        AlloyCar(id: "petrel-club", name: "Petrel Club",
            detail: "A compact homologation hatch with short gearing and a lively tail.", year: 1986, bodyStyle: "Hatchback",
            paintHex: "8FAFA4", price: 5000,
            stats: AlloyStats(power: 121, grip: 52, handling: 73, style: 61))
    }

    private static func cinderV8() -> AlloyCar {
        AlloyCar(id: "cinder-v8", name: "Cinder V8",
            detail: "A heavy fastback with deep torque and space for wide rear tires.", year: 2005, bodyStyle: "Fastback",
            paintHex: "AD563D", price: 10200,
            stats: AlloyStats(power: 312, grip: 62, handling: 46, style: 66))
    }

    private static func lumaSix() -> AlloyCar {
        AlloyCar(id: "luma-six", name: "Luma Six",
            detail: "A straight-six sports sedan with a compliant double-wishbone front end.", year: 1999, bodyStyle: "Sedan",
            paintHex: "CCD1BC", price: 7100,
            stats: AlloyStats(power: 196, grip: 60, handling: 53, style: 57))
    }

    private static func finch160() -> AlloyCar {
        AlloyCar(id: "finch-160", name: "Finch 160",
            detail: "A featherweight roadster with manual steering and narrow wheel wells.", year: 1992, bodyStyle: "Roadster",
            paintHex: "425A74", price: 5100,
            stats: AlloyStats(power: 132, grip: 52, handling: 79, style: 50))
    }

    private static func aldenSport() -> AlloyCar {
        AlloyCar(id: "alden-sport", name: "Alden Sport",
            detail: "A turbo estate with a long wheelbase and a planted four-wheel-drive chassis.", year: 2008, bodyStyle: "Wagon",
            paintHex: "B7CBD5", price: 7700,
            stats: AlloyStats(power: 231, grip: 69, handling: 55, style: 44))
    }

    private static func corbelR() -> AlloyCar {
        AlloyCar(id: "corbel-r", name: "Corbel R",
            detail: "A compact turbo coupe built around its reinforced rear subframe.", year: 2002, bodyStyle: "Coupe",
            paintHex: "C48647", price: 8300,
            stats: AlloyStats(power: 244, grip: 67, handling: 62, style: 59))
    }

    private static func meridianSC() -> AlloyCar {
        AlloyCar(id: "meridian-sc", name: "Meridian SC",
            detail: "A supercharged tourer with long gearing and a broad torque curve.", year: 1998, bodyStyle: "Fastback",
            paintHex: "806A85", price: 9200,
            stats: AlloyStats(power: 281, grip: 58, handling: 48, style: 65))
    }

    private static func arcwellST() -> AlloyCar {
        AlloyCar(id: "arcwell-st", name: "Arcwell ST",
            detail: "A muscular hot hatch with a limited-slip front axle.", year: 2011, bodyStyle: "Hatchback",
            paintHex: "95A6A9", price: 7700,
            stats: AlloyStats(power: 221, grip: 73, handling: 64, style: 46))
    }

    private static func ternRallye() -> AlloyCar {
        AlloyCar(id: "tern-rallye", name: "Tern Rallye",
            detail: "A short-overhang special with a close-ratio transmission.", year: 1984, bodyStyle: "Hatchback",
            paintHex: "CFB8A0", price: 5200,
            stats: AlloyStats(power: 126, grip: 56, handling: 78, style: 64))
    }

    private static func flint300() -> AlloyCar {
        AlloyCar(id: "flint-300", name: "Flint 300",
            detail: "A rear-drive executive shell with a large engine bay.", year: 1995, bodyStyle: "Sedan",
            paintHex: "695957", price: 7600,
            stats: AlloyStats(power: 229, grip: 61, handling: 48, style: 54))
    }

    private static func valeSpider() -> AlloyCar {
        AlloyCar(id: "vale-spider", name: "Vale Spider",
            detail: "A mid-engine roadster with low seating and exposed rear vents.", year: 2006, bodyStyle: "Roadster",
            paintHex: "B66A53", price: 8000,
            stats: AlloyStats(power: 211, grip: 61, handling: 76, style: 69))
    }

    private static func dartlineGT() -> AlloyCar {
        AlloyCar(id: "dartline-gt", name: "Dartline GT",
            detail: "An aluminum-bodied coupe with precise steering and a high redline.", year: 2009, bodyStyle: "Coupe",
            paintHex: "596E79", price: 9200,
            stats: AlloyStats(power: 268, grip: 71, handling: 66, style: 62))
    }

    private static func nocturneLE() -> AlloyCar {
        AlloyCar(id: "nocturne-le", name: "Nocturne LE",
            detail: "A wedge-shaped liftback distinguished by its wraparound rear glass.", year: 1988, bodyStyle: "Fastback",
            paintHex: "736782", price: 6500,
            stats: AlloyStats(power: 158, grip: 46, handling: 53, style: 77))
    }

    private static func rowanTS() -> AlloyCar {
        AlloyCar(id: "rowan-ts", name: "Rowan TS",
            detail: "A performance wagon with a torque-biased rear differential.", year: 2012, bodyStyle: "Wagon",
            paintHex: "526D60", price: 8600,
            stats: AlloyStats(power: 252, grip: 74, handling: 60, style: 53))
    }

    private static func cairn18() -> AlloyCar {
        AlloyCar(id: "cairn-18", name: "Cairn 18",
            detail: "A small box saloon with a simple, easy-to-adjust chassis.", year: 1985, bodyStyle: "Sedan",
            paintHex: "BAAD86", price: 4800,
            stats: AlloyStats(power: 116, grip: 49, handling: 67, style: 57))
    }

    private static func maris220() -> AlloyCar {
        AlloyCar(id: "maris-220", name: "Maris 220",
            detail: "A narrow-body twin-cam two-door with a near-even weight split.", year: 1993, bodyStyle: "Coupe",
            paintHex: "A9AFC3", price: 7000,
            stats: AlloyStats(power: 201, grip: 58, handling: 67, style: 58))
    }

    private static func vectoraSS() -> AlloyCar {
        AlloyCar(id: "vectora-ss", name: "Vectora SS",
            detail: "A steeply raked sports car with broad shoulders and tall final drive.", year: 2004, bodyStyle: "Fastback",
            paintHex: "CE9548", price: 9800,
            stats: AlloyStats(power: 289, grip: 66, handling: 56, style: 70))
    }

    private static func emberAlto() -> AlloyCar {
        AlloyCar(id: "ember-alto", name: "Ember Alto",
            detail: "A stiff, modern hatch with strong midrange and a quick rack.", year: 2014, bodyStyle: "Hatchback",
            paintHex: "A7554F", price: 8400,
            stats: AlloyStats(power: 236, grip: 76, handling: 72, style: 54))
    }

    private static func lindenV() -> AlloyCar {
        AlloyCar(id: "linden-v", name: "Linden V",
            detail: "A V-powered sport sedan with large factory brakes.", year: 2007, bodyStyle: "Sedan",
            paintHex: "BEC2B6", price: 9900,
            stats: AlloyStats(power: 306, grip: 68, handling: 54, style: 59))
    }

    private static func fennTarga() -> AlloyCar {
        AlloyCar(id: "fenn-targa", name: "Fenn Targa",
            detail: "A removable-roof special with a short tail and slim pillars.", year: 1987, bodyStyle: "Roadster",
            paintHex: "D7BD8B", price: 6100,
            stats: AlloyStats(power: 149, grip: 52, handling: 69, style: 74))
    }

    private static func sableTouring() -> AlloyCar {
        AlloyCar(id: "sable-touring", name: "Sable Touring",
            detail: "A compact touring estate with a strong rear axle.", year: 2000, bodyStyle: "Wagon",
            paintHex: "4B6979", price: 7200,
            stats: AlloyStats(power: 194, grip: 64, handling: 55, style: 62))
    }

    private static func beaconRX() -> AlloyCar {
        AlloyCar(id: "beacon-rx", name: "Beacon RX",
            detail: "A high-revving, front-mid-engine coupe with short overhangs.", year: 1996, bodyStyle: "Coupe",
            paintHex: "B76B42", price: 7800,
            stats: AlloyStats(power: 224, grip: 61, handling: 71, style: 63))
    }

    private static func gannetAero() -> AlloyCar {
        AlloyCar(id: "gannet-aero", name: "Gannet Aero",
            detail: "A streamlined liftback with a flat floor and a long sixth gear.", year: 2013, bodyStyle: "Fastback",
            paintHex: "9496A0", price: 10900,
            stats: AlloyStats(power: 327, grip: 72, handling: 64, style: 68))
    }

    private static func aquila16() -> AlloyCar {
        AlloyCar(id: "aquila-16", name: "Aquila 16",
            detail: "A twin-cam hot hatch with a light nose and minimal trim.", year: 1990, bodyStyle: "Hatchback",
            paintHex: "81A192", price: 5600,
            stats: AlloyStats(power: 151, grip: 58, handling: 75, style: 54))
    }

    private static func silvaL() -> AlloyCar {
        AlloyCar(id: "silva-l", name: "Silva L",
            detail: "A chrome-trimmed classic with forgiving springs and a roomy cabin.", year: 1979, bodyStyle: "Sedan",
            paintHex: "BCAB8D", price: 5100,
            stats: AlloyStats(power: 107, grip: 45, handling: 57, style: 79))
    }

    private static func nerisSL() -> AlloyCar {
        AlloyCar(id: "neris-sl", name: "Neris SL",
            detail: "A lightweight bonded chassis with a short steering ratio.", year: 2015, bodyStyle: "Roadster",
            paintHex: "C0CDD1", price: 9500,
            stats: AlloyStats(power: 259, grip: 72, handling: 82, style: 71))
    }

    private static func osprey4S() -> AlloyCar {
        AlloyCar(id: "osprey-4s", name: "Osprey 4S",
            detail: "A compact all-wheel-drive wagon with deep reserves of boost.", year: 2010, bodyStyle: "Wagon",
            paintHex: "586376", price: 9500,
            stats: AlloyStats(power: 287, grip: 79, handling: 58, style: 57))
    }

    private static func arcusTwin() -> AlloyCar {
        AlloyCar(id: "arcus-twin", name: "Arcus Twin",
            detail: "A twin-turbo coupe with a broad stance and reinforced sills.", year: 1999, bodyStyle: "Coupe",
            paintHex: "7B9C9F", price: 8500,
            stats: AlloyStats(power: 247, grip: 66, handling: 66, style: 65))
    }

    private static func dovetailSE() -> AlloyCar {
        AlloyCar(id: "dovetail-se", name: "Dovetail SE",
            detail: "A vintage fastback with a slim beltline and thin chrome bumpers.", year: 1983, bodyStyle: "Fastback",
            paintHex: "AC8E7C", price: 6100,
            stats: AlloyStats(power: 143, grip: 47, handling: 59, style: 81))
    }

    private static func talonR4() -> AlloyCar {
        AlloyCar(id: "talon-r4", name: "Talon R4",
            detail: "A short all-wheel-drive hatch set up for hard exits.", year: 2016, bodyStyle: "Hatchback",
            paintHex: "D6B95C", price: 9400,
            stats: AlloyStats(power: 273, grip: 81, handling: 75, style: 58))
    }

    private static func micaSix() -> AlloyCar {
        AlloyCar(id: "mica-six", name: "Mica Six",
            detail: "A refined sports saloon with a balanced straight-six layout.", year: 2001, bodyStyle: "Sedan",
            paintHex: "8A7181", price: 8500,
            stats: AlloyStats(power: 242, grip: 64, handling: 57, style: 66))
    }

    private static func rillRS() -> AlloyCar {
        AlloyCar(id: "rill-rs", name: "Rill RS",
            detail: "A low two-seater with delicate steering and a close-ratio box.", year: 1995, bodyStyle: "Roadster",
            paintHex: "B39A6A", price: 6400,
            stats: AlloyStats(power: 166, grip: 56, handling: 81, style: 62))
    }

    private static func palmerLT() -> AlloyCar {
        AlloyCar(id: "palmer-lt", name: "Palmer LT",
            detail: "A practical long-roof classic with a distinctive squared tail.", year: 1993, bodyStyle: "Wagon",
            paintHex: "829178", price: 6500,
            stats: AlloyStats(power: 162, grip: 56, handling: 50, style: 71))
    }

    private static func codaGTS() -> AlloyCar {
        AlloyCar(id: "coda-gts", name: "Coda GTS",
            detail: "A modern track coupe with a rigid shell and wide cooling ducts.", year: 2017, bodyStyle: "Coupe",
            paintHex: "A6B0B5", price: 12000,
            stats: AlloyStats(power: 361, grip: 82, handling: 73, style: 75))
    }

    private static func mistral28() -> AlloyCar {
        AlloyCar(id: "mistral-28", name: "Mistral 28",
            detail: "A sweeping fastback with a smooth six and passive rear steering.", year: 1992, bodyStyle: "Fastback",
            paintHex: "7588A3", price: 7600,
            stats: AlloyStats(power: 208, grip: 58, handling: 64, style: 72))
    }

    private static func pacerTwin() -> AlloyCar {
        AlloyCar(id: "pacer-twin", name: "Pacer Twin",
            detail: "A tiny naturally aspirated hatch built around a high-revving twin cam.", year: 1988, bodyStyle: "Hatchback",
            paintHex: "AE6C52", price: 5500,
            stats: AlloyStats(power: 139, grip: 57, handling: 77, style: 60))
    }

    private static func creweVeloce() -> AlloyCar {
        AlloyCar(id: "crewe-veloce", name: "Crewe Veloce",
            detail: "A wide-track saloon with adaptive damping and a compact turbo six.", year: 2018, bodyStyle: "Sedan",
            paintHex: "A1B3A7", price: 11200,
            stats: AlloyStats(power: 342, grip: 78, handling: 67, style: 64))
    }

    private static func brambleSC() -> AlloyCar {
        AlloyCar(id: "bramble-sc", name: "Bramble SC",
            detail: "A supercharged roadster with unassisted steering and minimal weight.", year: 2003, bodyStyle: "Roadster",
            paintHex: "758979", price: 8200,
            stats: AlloyStats(power: 224, grip: 67, handling: 81, style: 68))
    }

    private static func faradayXR() -> AlloyCar {
        AlloyCar(id: "faraday-xr", name: "Faraday XR",
            detail: "A rapid touring wagon with a strengthened transmission.", year: 2019, bodyStyle: "Wagon",
            paintHex: "83899B", price: 12000,
            stats: AlloyStats(power: 369, grip: 83, handling: 64, style: 67))
    }

    private static func crescentR() -> AlloyCar {
        AlloyCar(id: "crescent-r", name: "Crescent R",
            detail: "A hand-finished coupe with a slender roofline and inboard brakes.", year: 1982, bodyStyle: "Coupe",
            paintHex: "CFAB79", price: 6300,
            stats: AlloyStats(power: 153, grip: 51, handling: 65, style: 83))
    }

    private static func ravenportGT() -> AlloyCar {
        AlloyCar(id: "ravenport-gt", name: "Ravenport GT",
            detail: "A contemporary fastback with active dampers and a long, stable wheelbase.", year: 2020, bodyStyle: "Fastback",
            paintHex: "5A6672", price: 12800,
            stats: AlloyStats(power: 386, grip: 84, handling: 71, style: 79))
    }

}
