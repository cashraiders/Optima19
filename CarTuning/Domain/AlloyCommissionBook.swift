import Foundation

enum AlloyCommissionBook {
    static let all: [AlloyOrder] = [
        maraBellEngine(), tobyReedSuspension(), imaniWestWheels(), rhysHaleBody(),
        ninaChoPaint(), leonValeEngine(), cleoParkSuspension(), ashLinWheels(),
        tessMercerBody(), orenFoxPaint(), adaSternEngine(), julesVossSuspension(),
        opalKingWheels(), beauLaneBody(), raeDiazPaint(), ellisGrantEngine(),
        kitFraserSuspension(), luzVegaWheels(), remyFrostBody(), piaWellsPaint(),
        maxCairnEngine(), noorDeanSuspension(), lucaMossWheels(), minaKadeBody(),
        finnPagePaint(), irisYoungEngine(), gusNorthSuspension(), zoeLakeWheels(),
        drewFlintBody(), almaShorePaint(), maraBellSuspension(), tobyReedWheels(),
        imaniWestBody(), rhysHalePaint(), ninaChoEngine(), leonValeSuspension(),
        cleoParkWheels(), ashLinBody(), tessMercerPaint(), orenFoxEngine(),
        adaSternSuspension(), julesVossWheels(), opalKingBody(), beauLanePaint(),
        raeDiazEngine(), ellisGrantSuspension(), kitFraserWheels(), luzVegaBody(),
        remyFrostPaint(), piaWellsEngine(), maxCairnSuspension(), noorDeanWheels(),
        lucaMossBody(), minaKadePaint(), finnPageEngine(), irisYoungSuspension(),
        gusNorthWheels(), zoeLakeBody(), drewFlintPaint(), almaShoreEngine(),
        maraBellWheels(), tobyReedBody(), imaniWestPaint(), rhysHaleEngine(),
        ninaChoSuspension(), leonValeWheels(), cleoParkBody(), ashLinPaint(),
        tessMercerEngine(), orenFoxSuspension(), adaSternWheels(), julesVossBody(),
        opalKingPaint(), beauLaneEngine(), raeDiazSuspension(), ellisGrantWheels(),
        kitFraserBody(), luzVegaPaint(), remyFrostEngine(), piaWellsSuspension(),
        maxCairnWheels(), noorDeanBody(), lucaMossPaint(), minaKadeEngine(),
        finnPageSuspension(), irisYoungWheels(), gusNorthBody(), zoeLakePaint(),
        drewFlintEngine(), almaShoreSuspension(), maraBellBody(), tobyReedPaint(),
        imaniWestEngine(), rhysHaleSuspension(), ninaChoWheels(), leonValeBody(),
        cleoParkPaint(), ashLinEngine(), tessMercerSuspension(), orenFoxWheels(),
        adaSternBody(), julesVossPaint(), opalKingEngine(), beauLaneSuspension(),
        raeDiazWheels(), ellisGrantBody(), kitFraserPaint(), luzVegaEngine(),
        remyFrostSuspension(), piaWellsWheels(), maxCairnBody(), noorDeanPaint(),
        lucaMossEngine(), minaKadeSuspension(), finnPageWheels(), irisYoungBody(),
        gusNorthPaint(), zoeLakeEngine(), drewFlintSuspension(), almaShoreWheels(),
        maraBellPaint(), tobyReedEngine(), imaniWestSuspension(), rhysHaleWheels(),
        ninaChoBody(), leonValePaint(), cleoParkEngine(), ashLinSuspension(),
        tessMercerWheels(), orenFoxBody(), adaSternPaint(), julesVossEngine(),
        opalKingSuspension(), beauLaneWheels(), raeDiazBody(), ellisGrantPaint(),
        kitFraserEngine(), luzVegaSuspension(), remyFrostWheels(), piaWellsBody(),
        maxCairnPaint(), noorDeanEngine(), lucaMossSuspension(), minaKadeWheels(),
        finnPageBody(), irisYoungPaint(), gusNorthEngine(), zoeLakeSuspension(),
        drewFlintWheels(), almaShoreBody(),
    ]

    private static let clients = Dictionary(uniqueKeysWithValues: AlloyClientBook.all.map { ($0.id, $0) })

    private static func commission(client id: String, car: String, name: String, need: String, category: AlloyCategory, target: Int, reward: Int, reputation: Int) -> AlloyOrder {
        let client = clients[id]!
        let profile = "\(client.name) works as \(client.article) \(client.trade) in \(client.district) and is preparing for \(client.interest)."
        return AlloyOrder(id: "\(id)-\(category.rawValue)", name: name, detail: "\(profile) \(need)", client: client.name, carID: car, reward: reward, requiredCategory: category, target: target, reputation: reputation)
    }

    private static func maraBellEngine() -> AlloyOrder {
        commission(client: "mara-bell", car: "kestrel-rs",
            name: "Second Wind", need: "Quicker acceleration will make the long uphill section easier.",
            category: .engine, target: 200, reward: 2188, reputation: 6)
    }

    private static func tobyReedSuspension() -> AlloyOrder {
        commission(client: "toby-reed", car: "petrel-club",
            name: "Between the Bends", need: "Improve the way the car handles crests and compressions.",
            category: .suspension, target: 78, reward: 1795, reputation: 4)
    }

    private static func imaniWestWheels() -> AlloyOrder {
        commission(client: "imani-west", car: "arcwell-st",
            name: "Contact Patch", need: "The current tires lose their hold on corner exit.",
            category: .wheels, target: 79, reward: 2020, reputation: 4)
    }

    private static func rhysHaleBody() -> AlloyOrder {
        commission(client: "rhys-hale", car: "cairn-18",
            name: "Body Lines", need: "A bodywork change should give the car a distinct identity.",
            category: .body, target: 64, reward: 2245, reputation: 5)
    }

    private static func ninaChoPaint() -> AlloyOrder {
        commission(client: "nina-cho", car: "beacon-rx",
            name: "Color Study", need: "The finish needs depth for the next gathering.",
            category: .paint, target: 71, reward: 1990, reputation: 5)
    }

    private static func leonValeEngine() -> AlloyOrder {
        commission(client: "leon-vale", car: "dovetail-se",
            name: "A Stronger Exit", need: "Fit an engine with enough power for confident overtaking.",
            category: .engine, target: 168, reward: 2770, reputation: 7)
    }

    private static func cleoParkSuspension() -> AlloyOrder {
        commission(client: "cleo-park", car: "pacer-twin",
            name: "Corner Balance", need: "The chassis needs to settle sooner on corner entry.",
            category: .suspension, target: 87, reward: 2440, reputation: 5)
    }

    private static func ashLinWheels() -> AlloyOrder {
        commission(client: "ash-lin", car: "aster-si",
            name: "Calm Cornering", need: "Fit a wheel package that will carry speed through bends.",
            category: .wheels, target: 68, reward: 2665, reputation: 5)
    }

    private static func tessMercerBody() -> AlloyOrder {
        commission(client: "tess-mercer", car: "cinder-v8",
            name: "Silhouette Study", need: "The owner wants a stronger silhouette in profile.",
            category: .body, target: 78, reward: 2410, reputation: 5)
    }

    private static func orenFoxPaint() -> AlloyOrder {
        commission(client: "oren-fox", car: "tern-rallye",
            name: "New Hue", need: "A fresh paint finish is the focus of this commission.",
            category: .paint, target: 77, reward: 2635, reputation: 5)
    }

    private static func adaSternEngine() -> AlloyOrder {
        commission(client: "ada-stern", car: "maris-220",
            name: "Second Wind", need: "Quicker acceleration will make the long uphill section easier.",
            category: .engine, target: 241, reward: 3520, reputation: 9)
    }

    private static func julesVossSuspension() -> AlloyOrder {
        commission(client: "jules-voss", car: "gannet-aero",
            name: "Between the Bends", need: "Improve the way the car handles crests and compressions.",
            category: .suspension, target: 79, reward: 3085, reputation: 6)
    }

    private static func opalKingWheels() -> AlloyOrder {
        commission(client: "opal-king", car: "talon-r4",
            name: "Contact Patch", need: "The current tires lose their hold on corner exit.",
            category: .wheels, target: 97, reward: 2830, reputation: 6)
    }

    private static func beauLaneBody() -> AlloyOrder {
        commission(client: "beau-lane", car: "crewe-veloce",
            name: "Body Lines", need: "A bodywork change should give the car a distinct identity.",
            category: .body, target: 81, reward: 3055, reputation: 6)
    }

    private static func raeDiazPaint() -> AlloyOrder {
        commission(client: "rae-diaz", car: "strand-240",
            name: "Color Study", need: "The finish needs depth for the next gathering.",
            category: .paint, target: 74, reward: 3280, reputation: 6)
    }

    private static func ellisGrantEngine() -> AlloyOrder {
        commission(client: "ellis-grant", car: "luma-six",
            name: "A Stronger Exit", need: "Fit an engine with enough power for confident overtaking.",
            category: .engine, target: 251, reward: 4270, reputation: 11)
    }

    private static func kitFraserSuspension() -> AlloyOrder {
        commission(client: "kit-fraser", car: "flint-300",
            name: "Corner Balance", need: "The chassis needs to settle sooner on corner entry.",
            category: .suspension, target: 68, reward: 3250, reputation: 6)
    }

    private static func luzVegaWheels() -> AlloyOrder {
        commission(client: "luz-vega", car: "vectora-ss",
            name: "Calm Cornering", need: "Fit a wheel package that will carry speed through bends.",
            category: .wheels, target: 70, reward: 1690, reputation: 4)
    }

    private static func remyFrostBody() -> AlloyOrder {
        commission(client: "remy-frost", car: "aquila-16",
            name: "Silhouette Study", need: "The owner wants a stronger silhouette in profile.",
            category: .body, target: 59, reward: 1915, reputation: 4)
    }

    private static func piaWellsPaint() -> AlloyOrder {
        commission(client: "pia-wells", car: "mica-six",
            name: "New Hue", need: "A fresh paint finish is the focus of this commission.",
            category: .paint, target: 72, reward: 2140, reputation: 4)
    }

    private static func maxCairnEngine() -> AlloyOrder {
        commission(client: "max-cairn", car: "bramble-sc",
            name: "Second Wind", need: "Quicker acceleration will make the long uphill section easier.",
            category: .engine, target: 246, reward: 2524, reputation: 7)
    }

    private static func noorDeanSuspension() -> AlloyOrder {
        commission(client: "noor-dean", car: "vela-sprint",
            name: "Between the Bends", need: "Improve the way the car handles crests and compressions.",
            category: .suspension, target: 80, reward: 2110, reputation: 5)
    }

    private static func lucaMossWheels() -> AlloyOrder {
        commission(client: "luca-moss", car: "finch-160",
            name: "Contact Patch", need: "The current tires lose their hold on corner exit.",
            category: .wheels, target: 61, reward: 2335, reputation: 5)
    }

    private static func minaKadeBody() -> AlloyOrder {
        commission(client: "mina-kade", car: "vale-spider",
            name: "Body Lines", need: "A bodywork change should give the car a distinct identity.",
            category: .body, target: 79, reward: 2560, reputation: 5)
    }

    private static func finnPagePaint() -> AlloyOrder {
        commission(client: "finn-page", car: "ember-alto",
            name: "Color Study", need: "The finish needs depth for the next gathering.",
            category: .paint, target: 65, reward: 2305, reputation: 5)
    }

    private static func irisYoungEngine() -> AlloyOrder {
        commission(client: "iris-young", car: "silva-l",
            name: "A Stronger Exit", need: "Fit an engine with enough power for confident overtaking.",
            category: .engine, target: 144, reward: 3274, reputation: 9)
    }

    private static func gusNorthSuspension() -> AlloyOrder {
        commission(client: "gus-north", car: "rill-rs",
            name: "Corner Balance", need: "The chassis needs to settle sooner on corner entry.",
            category: .suspension, target: 94, reward: 2755, reputation: 5)
    }

    private static func zoeLakeWheels() -> AlloyOrder {
        commission(client: "zoe-lake", car: "faraday-xr",
            name: "Calm Cornering", need: "Fit a wheel package that will carry speed through bends.",
            category: .wheels, target: 97, reward: 2980, reputation: 6)
    }

    private static func drewFlintBody() -> AlloyOrder {
        commission(client: "drew-flint", car: "oriole-gt",
            name: "Silhouette Study", need: "The owner wants a stronger silhouette in profile.",
            category: .body, target: 73, reward: 2725, reputation: 6)
    }

    private static func almaShorePaint() -> AlloyOrder {
        commission(client: "alma-shore", car: "alden-sport",
            name: "New Hue", need: "A fresh paint finish is the focus of this commission.",
            category: .paint, target: 60, reward: 2950, reputation: 6)
    }

    private static func maraBellSuspension() -> AlloyOrder {
        commission(client: "mara-bell", car: "meridian-sc",
            name: "Settled Chassis", need: "The owner wants crisper changes of direction.",
            category: .suspension, target: 55, reward: 1885, reputation: 5)
    }

    private static func tobyReedWheels() -> AlloyOrder {
        commission(client: "toby-reed", car: "rowan-ts",
            name: "Fresh Footprint", need: "The front tires struggle to maintain their line.",
            category: .wheels, target: 82, reward: 2110, reputation: 5)
    }

    private static func imaniWestBody() -> AlloyOrder {
        commission(client: "imani-west", car: "sable-touring",
            name: "Sharper Profile", need: "Give the car more presence with a new body component.",
            category: .body, target: 71, reward: 2335, reputation: 5)
    }

    private static func rhysHalePaint() -> AlloyOrder {
        commission(client: "rhys-hale", car: "arcus-twin",
            name: "Reflected Light", need: "The body needs a distinctive finish under the lights.",
            category: .paint, target: 75, reward: 2560, reputation: 5)
    }

    private static func ninaChoEngine() -> AlloyOrder {
        commission(client: "nina-cho", car: "mistral-28",
            name: "Faster Departure", need: "The standard engine runs out of pull on the longest straight.",
            category: .engine, target: 235, reward: 2734, reputation: 7)
    }

    private static func leonValeSuspension() -> AlloyOrder {
        commission(client: "leon-vale", car: "kestrel-rs",
            name: "Steady on Entry", need: "A sharper front response will help with the linked turns.",
            category: .suspension, target: 70, reward: 2530, reputation: 5)
    }

    private static func cleoParkWheels() -> AlloyOrder {
        commission(client: "cleo-park", car: "petrel-club",
            name: "A Better Footing", need: "More mechanical grip would help in the tight sections.",
            category: .wheels, target: 65, reward: 2755, reputation: 5)
    }

    private static func ashLinBody() -> AlloyOrder {
        commission(client: "ash-lin", car: "arcwell-st",
            name: "Lower Horizon", need: "A more deliberate panel line will help the car stand out.",
            category: .body, target: 60, reward: 2980, reputation: 6)
    }

    private static func tessMercerPaint() -> AlloyOrder {
        commission(client: "tess-mercer", car: "cairn-18",
            name: "Fresh Coat", need: "A new finish should show off the shape of the panels.",
            category: .paint, target: 72, reward: 2725, reputation: 6)
    }

    private static func orenFoxEngine() -> AlloyOrder {
        commission(client: "oren-fox", car: "beacon-rx",
            name: "Overtaking Room", need: "The owner wants room to build speed before the next bend.",
            category: .engine, target: 266, reward: 3484, reputation: 10)
    }

    private static func adaSternSuspension() -> AlloyOrder {
        commission(client: "ada-stern", car: "dovetail-se",
            name: "Settled Chassis", need: "The owner wants crisper changes of direction.",
            category: .suspension, target: 76, reward: 3175, reputation: 6)
    }

    private static func julesVossWheels() -> AlloyOrder {
        commission(client: "jules-voss", car: "pacer-twin",
            name: "Fresh Footprint", need: "The front tires struggle to maintain their line.",
            category: .wheels, target: 75, reward: 3400, reputation: 6)
    }

    private static func opalKingBody() -> AlloyOrder {
        commission(client: "opal-king", car: "aster-si",
            name: "Sharper Profile", need: "Give the car more presence with a new body component.",
            category: .body, target: 62, reward: 3145, reputation: 6)
    }

    private static func beauLanePaint() -> AlloyOrder {
        commission(client: "beau-lane", car: "cinder-v8",
            name: "Reflected Light", need: "The body needs a distinctive finish under the lights.",
            category: .paint, target: 86, reward: 3370, reputation: 6)
    }

    private static func raeDiazEngine() -> AlloyOrder {
        commission(client: "rae-diaz", car: "tern-rallye",
            name: "Faster Departure", need: "The standard engine runs out of pull on the longest straight.",
            category: .engine, target: 183, reward: 4234, reputation: 12)
    }

    private static func ellisGrantSuspension() -> AlloyOrder {
        commission(client: "ellis-grant", car: "maris-220",
            name: "Steady on Entry", need: "A sharper front response will help with the linked turns.",
            category: .suspension, target: 72, reward: 2035, reputation: 4)
    }

    private static func kitFraserWheels() -> AlloyOrder {
        commission(client: "kit-fraser", car: "gannet-aero",
            name: "A Better Footing", need: "More mechanical grip would help in the tight sections.",
            category: .wheels, target: 78, reward: 1780, reputation: 4)
    }

    private static func luzVegaBody() -> AlloyOrder {
        commission(client: "luz-vega", car: "talon-r4",
            name: "Lower Horizon", need: "A more deliberate panel line will help the car stand out.",
            category: .body, target: 65, reward: 2005, reputation: 5)
    }

    private static func remyFrostPaint() -> AlloyOrder {
        commission(client: "remy-frost", car: "crewe-veloce",
            name: "Fresh Coat", need: "A new finish should show off the shape of the panels.",
            category: .paint, target: 72, reward: 2230, reputation: 5)
    }

    private static func piaWellsEngine() -> AlloyOrder {
        commission(client: "pia-wells", car: "strand-240",
            name: "Overtaking Room", need: "The owner wants room to build speed before the next bend.",
            category: .engine, target: 181, reward: 2968, reputation: 7)
    }

    private static func maxCairnSuspension() -> AlloyOrder {
        commission(client: "max-cairn", car: "luma-six",
            name: "Settled Chassis", need: "The owner wants crisper changes of direction.",
            category: .suspension, target: 63, reward: 2200, reputation: 5)
    }

    private static func noorDeanWheels() -> AlloyOrder {
        commission(client: "noor-dean", car: "flint-300",
            name: "Fresh Footprint", need: "The front tires struggle to maintain their line.",
            category: .wheels, target: 72, reward: 2425, reputation: 5)
    }

    private static func lucaMossBody() -> AlloyOrder {
        commission(client: "luca-moss", car: "vectora-ss",
            name: "Sharper Profile", need: "Give the car more presence with a new body component.",
            category: .body, target: 82, reward: 2650, reputation: 5)
    }

    private static func minaKadePaint() -> AlloyOrder {
        commission(client: "mina-kade", car: "aquila-16",
            name: "Reflected Light", need: "The body needs a distinctive finish under the lights.",
            category: .paint, target: 67, reward: 2875, reputation: 5)
    }

    private static func finnPageEngine() -> AlloyOrder {
        commission(client: "finn-page", car: "mica-six",
            name: "Faster Departure", need: "The standard engine runs out of pull on the longest straight.",
            category: .engine, target: 281, reward: 3238, reputation: 9)
    }

    private static func irisYoungSuspension() -> AlloyOrder {
        commission(client: "iris-young", car: "bramble-sc",
            name: "Steady on Entry", need: "A sharper front response will help with the linked turns.",
            category: .suspension, target: 96, reward: 2845, reputation: 6)
    }

    private static func gusNorthWheels() -> AlloyOrder {
        commission(client: "gus-north", car: "vela-sprint",
            name: "A Better Footing", need: "More mechanical grip would help in the tight sections.",
            category: .wheels, target: 77, reward: 3070, reputation: 6)
    }

    private static func zoeLakeBody() -> AlloyOrder {
        commission(client: "zoe-lake", car: "finch-160",
            name: "Lower Horizon", need: "A more deliberate panel line will help the car stand out.",
            category: .body, target: 67, reward: 3295, reputation: 6)
    }

    private static func drewFlintPaint() -> AlloyOrder {
        commission(client: "drew-flint", car: "vale-spider",
            name: "Fresh Coat", need: "A new finish should show off the shape of the panels.",
            category: .paint, target: 87, reward: 3040, reputation: 6)
    }

    private static func almaShoreEngine() -> AlloyOrder {
        commission(client: "alma-shore", car: "ember-alto",
            name: "Overtaking Room", need: "The owner wants room to build speed before the next bend.",
            category: .engine, target: 290, reward: 3988, reputation: 11)
    }

    private static func maraBellWheels() -> AlloyOrder {
        commission(client: "mara-bell", car: "fenn-targa",
            name: "Sure Grip", need: "The owner wants a more confident contact patch.",
            category: .wheels, target: 62, reward: 2200, reputation: 5)
    }

    private static func tobyReedBody() -> AlloyOrder {
        commission(client: "toby-reed", car: "osprey-4s",
            name: "Panel Work", need: "The owner wants a recognizable outline from the paddock.",
            category: .body, target: 68, reward: 2425, reputation: 5)
    }

    private static func imaniWestPaint() -> AlloyOrder {
        commission(client: "imani-west", car: "coda-gts",
            name: "Gallery Finish", need: "The owner is looking for a color with more character.",
            category: .paint, target: 87, reward: 2650, reputation: 5)
    }

    private static func rhysHaleEngine() -> AlloyOrder {
        commission(client: "rhys-hale", car: "ravenport-gt",
            name: "Long Straight", need: "A livelier powertrain is the priority for this visit.",
            category: .engine, target: 415, reward: 3178, reputation: 8)
    }

    private static func ninaChoSuspension() -> AlloyOrder {
        commission(client: "nina-cho", car: "halden-lx",
            name: "Clean Turn-In", need: "The car rolls wide on long bends.",
            category: .suspension, target: 74, reward: 2620, reputation: 6)
    }

    private static func leonValeWheels() -> AlloyOrder {
        commission(client: "leon-vale", car: "meridian-sc",
            name: "Sticking Point", need: "A grippier wheel package is the first priority.",
            category: .wheels, target: 73, reward: 2845, reputation: 6)
    }

    private static func cleoParkBody() -> AlloyOrder {
        commission(client: "cleo-park", car: "rowan-ts",
            name: "A Wider Stance", need: "The factory bodywork looks too plain for the occasion.",
            category: .body, target: 69, reward: 3070, reputation: 6)
    }

    private static func ashLinPaint() -> AlloyOrder {
        commission(client: "ash-lin", car: "sable-touring",
            name: "A Fine Finish", need: "Find a finish that will stand out at the next meet.",
            category: .paint, target: 79, reward: 3295, reputation: 6)
    }

    private static func tessMercerEngine() -> AlloyOrder {
        commission(client: "tess-mercer", car: "arcus-twin",
            name: "Open Road Pull", need: "A stronger midrange would suit the return trip.",
            category: .engine, target: 291, reward: 3448, reputation: 10)
    }

    private static func orenFoxSuspension() -> AlloyOrder {
        commission(client: "oren-fox", car: "mistral-28",
            name: "Ridge Control", need: "The car needs more predictable balance between corners.",
            category: .suspension, target: 83, reward: 3265, reputation: 6)
    }

    private static func adaSternWheels() -> AlloyOrder {
        commission(client: "ada-stern", car: "kestrel-rs",
            name: "Sure Grip", need: "The owner wants a more confident contact patch.",
            category: .wheels, target: 74, reward: 3490, reputation: 6)
    }

    private static func julesVossBody() -> AlloyOrder {
        commission(client: "jules-voss", car: "petrel-club",
            name: "Panel Work", need: "The owner wants a recognizable outline from the paddock.",
            category: .body, target: 65, reward: 1930, reputation: 4)
    }

    private static func opalKingPaint() -> AlloyOrder {
        commission(client: "opal-king", car: "arcwell-st",
            name: "Gallery Finish", need: "The owner is looking for a color with more character.",
            category: .paint, target: 51, reward: 1675, reputation: 4)
    }

    private static func beauLaneEngine() -> AlloyOrder {
        commission(client: "beau-lane", car: "cairn-18",
            name: "Long Straight", need: "A livelier powertrain is the priority for this visit.",
            category: .engine, target: 127, reward: 2182, reputation: 5)
    }

    private static func raeDiazSuspension() -> AlloyOrder {
        commission(client: "rae-diaz", car: "beacon-rx",
            name: "Clean Turn-In", need: "The car rolls wide on long bends.",
            category: .suspension, target: 78, reward: 2125, reputation: 5)
    }

    private static func ellisGrantWheels() -> AlloyOrder {
        commission(client: "ellis-grant", car: "dovetail-se",
            name: "Sticking Point", need: "A grippier wheel package is the first priority.",
            category: .wheels, target: 55, reward: 2350, reputation: 5)
    }

    private static func kitFraserBody() -> AlloyOrder {
        commission(client: "kit-fraser", car: "pacer-twin",
            name: "A Wider Stance", need: "The factory bodywork looks too plain for the occasion.",
            category: .body, target: 69, reward: 2095, reputation: 5)
    }

    private static func luzVegaPaint() -> AlloyOrder {
        commission(client: "luz-vega", car: "aster-si",
            name: "A Fine Finish", need: "Find a finish that will stand out at the next meet.",
            category: .paint, target: 53, reward: 2320, reputation: 5)
    }

    private static func remyFrostEngine() -> AlloyOrder {
        commission(client: "remy-frost", car: "cinder-v8",
            name: "Open Road Pull", need: "A stronger midrange would suit the return trip.",
            category: .engine, target: 338, reward: 2932, reputation: 7)
    }

    private static func piaWellsSuspension() -> AlloyOrder {
        commission(client: "pia-wells", car: "tern-rallye",
            name: "Ridge Control", need: "The car needs more predictable balance between corners.",
            category: .suspension, target: 90, reward: 2770, reputation: 5)
    }

    private static func maxCairnWheels() -> AlloyOrder {
        commission(client: "max-cairn", car: "maris-220",
            name: "Sure Grip", need: "The owner wants a more confident contact patch.",
            category: .wheels, target: 71, reward: 2515, reputation: 5)
    }

    private static func noorDeanBody() -> AlloyOrder {
        commission(client: "noor-dean", car: "gannet-aero",
            name: "Panel Work", need: "The owner wants a recognizable outline from the paddock.",
            category: .body, target: 82, reward: 2740, reputation: 6)
    }

    private static func lucaMossPaint() -> AlloyOrder {
        commission(client: "luca-moss", car: "talon-r4",
            name: "Gallery Finish", need: "The owner is looking for a color with more character.",
            category: .paint, target: 73, reward: 2965, reputation: 6)
    }

    private static func minaKadeEngine() -> AlloyOrder {
        commission(client: "mina-kade", car: "crewe-veloce",
            name: "Long Straight", need: "A livelier powertrain is the priority for this visit.",
            category: .engine, target: 383, reward: 3682, reputation: 9)
    }

    private static func finnPageSuspension() -> AlloyOrder {
        commission(client: "finn-page", car: "strand-240",
            name: "Clean Turn-In", need: "The car rolls wide on long bends.",
            category: .suspension, target: 62, reward: 2935, reputation: 6)
    }

    private static func irisYoungWheels() -> AlloyOrder {
        commission(client: "iris-young", car: "luma-six",
            name: "Sticking Point", need: "A grippier wheel package is the first priority.",
            category: .wheels, target: 78, reward: 3160, reputation: 6)
    }

    private static func gusNorthBody() -> AlloyOrder {
        commission(client: "gus-north", car: "flint-300",
            name: "A Wider Stance", need: "The factory bodywork looks too plain for the occasion.",
            category: .body, target: 73, reward: 3385, reputation: 6)
    }

    private static func zoeLakePaint() -> AlloyOrder {
        commission(client: "zoe-lake", car: "vectora-ss",
            name: "A Fine Finish", need: "Find a finish that will stand out at the next meet.",
            category: .paint, target: 90, reward: 3610, reputation: 6)
    }

    private static func drewFlintEngine() -> AlloyOrder {
        commission(client: "drew-flint", car: "aquila-16",
            name: "Open Road Pull", need: "A stronger midrange would suit the return trip.",
            category: .engine, target: 207, reward: 3952, reputation: 12)
    }

    private static func almaShoreSuspension() -> AlloyOrder {
        commission(client: "alma-shore", car: "mica-six",
            name: "Ridge Control", need: "The car needs more predictable balance between corners.",
            category: .suspension, target: 62, reward: 1795, reputation: 4)
    }

    private static func maraBellBody() -> AlloyOrder {
        commission(client: "mara-bell", car: "palmer-lt",
            name: "Body Lines", need: "A bodywork change should give the car a distinct identity.",
            category: .body, target: 84, reward: 2515, reputation: 5)
    }

    private static func tobyReedPaint() -> AlloyOrder {
        commission(client: "toby-reed", car: "crescent-r",
            name: "Color Study", need: "The finish needs depth for the next gathering.",
            category: .paint, target: 97, reward: 2740, reputation: 6)
    }

    private static func imaniWestEngine() -> AlloyOrder {
        commission(client: "imani-west", car: "morrow-s",
            name: "A Stronger Exit", need: "Fit an engine with enough power for confident overtaking.",
            category: .engine, target: 236, reward: 3142, reputation: 8)
    }

    private static func rhysHaleSuspension() -> AlloyOrder {
        commission(client: "rhys-hale", car: "corbel-r",
            name: "Corner Balance", need: "The chassis needs to settle sooner on corner entry.",
            category: .suspension, target: 78, reward: 3190, reputation: 6)
    }

    private static func ninaChoWheels() -> AlloyOrder {
        commission(client: "nina-cho", car: "nocturne-le",
            name: "Calm Cornering", need: "Fit a wheel package that will carry speed through bends.",
            category: .wheels, target: 63, reward: 2935, reputation: 6)
    }

    private static func leonValeBody() -> AlloyOrder {
        commission(client: "leon-vale", car: "fenn-targa",
            name: "Silhouette Study", need: "The owner wants a stronger silhouette in profile.",
            category: .body, target: 92, reward: 3160, reputation: 6)
    }

    private static func cleoParkPaint() -> AlloyOrder {
        commission(client: "cleo-park", car: "osprey-4s",
            name: "New Hue", need: "A fresh paint finish is the focus of this commission.",
            category: .paint, target: 76, reward: 3385, reputation: 6)
    }

    private static func ashLinEngine() -> AlloyOrder {
        commission(client: "ash-lin", car: "coda-gts",
            name: "Second Wind", need: "Quicker acceleration will make the long uphill section easier.",
            category: .engine, target: 407, reward: 3892, reputation: 10)
    }

    private static func tessMercerSuspension() -> AlloyOrder {
        commission(client: "tess-mercer", car: "ravenport-gt",
            name: "Between the Bends", need: "Improve the way the car handles crests and compressions.",
            category: .suspension, target: 75, reward: 1570, reputation: 4)
    }

    private static func orenFoxWheels() -> AlloyOrder {
        commission(client: "oren-fox", car: "halden-lx",
            name: "Contact Patch", need: "The current tires lose their hold on corner exit.",
            category: .wheels, target: 58, reward: 1795, reputation: 4)
    }

    private static func adaSternBody() -> AlloyOrder {
        commission(client: "ada-stern", car: "meridian-sc",
            name: "Body Lines", need: "A bodywork change should give the car a distinct identity.",
            category: .body, target: 71, reward: 2020, reputation: 4)
    }

    private static func julesVossPaint() -> AlloyOrder {
        commission(client: "jules-voss", car: "rowan-ts",
            name: "Color Study", need: "The finish needs depth for the next gathering.",
            category: .paint, target: 60, reward: 2245, reputation: 5)
    }

    private static func opalKingEngine() -> AlloyOrder {
        commission(client: "opal-king", car: "sable-touring",
            name: "A Stronger Exit", need: "Fit an engine with enough power for confident overtaking.",
            category: .engine, target: 207, reward: 2146, reputation: 5)
    }

    private static func beauLaneSuspension() -> AlloyOrder {
        commission(client: "beau-lane", car: "arcus-twin",
            name: "Corner Balance", need: "The chassis needs to settle sooner on corner entry.",
            category: .suspension, target: 75, reward: 2215, reputation: 5)
    }

    private static func raeDiazWheels() -> AlloyOrder {
        commission(client: "rae-diaz", car: "mistral-28",
            name: "Calm Cornering", need: "Fit a wheel package that will carry speed through bends.",
            category: .wheels, target: 68, reward: 2440, reputation: 5)
    }

    private static func ellisGrantBody() -> AlloyOrder {
        commission(client: "ellis-grant", car: "kestrel-rs",
            name: "Silhouette Study", need: "The owner wants a stronger silhouette in profile.",
            category: .body, target: 60, reward: 2665, reputation: 5)
    }

    private static func kitFraserPaint() -> AlloyOrder {
        commission(client: "kit-fraser", car: "petrel-club",
            name: "New Hue", need: "A fresh paint finish is the focus of this commission.",
            category: .paint, target: 73, reward: 2410, reputation: 5)
    }

    private static func luzVegaEngine() -> AlloyOrder {
        commission(client: "luz-vega", car: "arcwell-st",
            name: "Second Wind", need: "Quicker acceleration will make the long uphill section easier.",
            category: .engine, target: 249, reward: 2896, reputation: 8)
    }

    private static func remyFrostSuspension() -> AlloyOrder {
        commission(client: "remy-frost", car: "cairn-18",
            name: "Between the Bends", need: "Improve the way the car handles crests and compressions.",
            category: .suspension, target: 81, reward: 2860, reputation: 6)
    }

    private static func piaWellsWheels() -> AlloyOrder {
        commission(client: "pia-wells", car: "beacon-rx",
            name: "Contact Patch", need: "The current tires lose their hold on corner exit.",
            category: .wheels, target: 76, reward: 3085, reputation: 6)
    }

    private static func maxCairnBody() -> AlloyOrder {
        commission(client: "max-cairn", car: "dovetail-se",
            name: "Body Lines", need: "A bodywork change should give the car a distinct identity.",
            category: .body, target: 97, reward: 2830, reputation: 6)
    }

    private static func noorDeanPaint() -> AlloyOrder {
        commission(client: "noor-dean", car: "pacer-twin",
            name: "Color Study", need: "The finish needs depth for the next gathering.",
            category: .paint, target: 77, reward: 3055, reputation: 6)
    }

    private static func lucaMossEngine() -> AlloyOrder {
        commission(client: "luca-moss", car: "aster-si",
            name: "A Stronger Exit", need: "Fit an engine with enough power for confident overtaking.",
            category: .engine, target: 185, reward: 3646, reputation: 10)
    }

    private static func minaKadeSuspension() -> AlloyOrder {
        commission(client: "mina-kade", car: "cinder-v8",
            name: "Corner Balance", need: "The chassis needs to settle sooner on corner entry.",
            category: .suspension, target: 65, reward: 3505, reputation: 6)
    }

    private static func finnPageWheels() -> AlloyOrder {
        commission(client: "finn-page", car: "tern-rallye",
            name: "Calm Cornering", need: "Fit a wheel package that will carry speed through bends.",
            category: .wheels, target: 76, reward: 3250, reputation: 6)
    }

    private static func irisYoungBody() -> AlloyOrder {
        commission(client: "iris-young", car: "maris-220",
            name: "Silhouette Study", need: "The owner wants a stronger silhouette in profile.",
            category: .body, target: 62, reward: 1690, reputation: 4)
    }

    private static func gusNorthPaint() -> AlloyOrder {
        commission(client: "gus-north", car: "gannet-aero",
            name: "New Hue", need: "A fresh paint finish is the focus of this commission.",
            category: .paint, target: 73, reward: 1915, reputation: 4)
    }

    private static func zoeLakeEngine() -> AlloyOrder {
        commission(client: "zoe-lake", car: "talon-r4",
            name: "Second Wind", need: "Quicker acceleration will make the long uphill section easier.",
            category: .engine, target: 283, reward: 2380, reputation: 5)
    }

    private static func drewFlintSuspension() -> AlloyOrder {
        commission(client: "drew-flint", car: "crewe-veloce",
            name: "Between the Bends", need: "Improve the way the car handles crests and compressions.",
            category: .suspension, target: 74, reward: 1885, reputation: 5)
    }

    private static func almaShoreWheels() -> AlloyOrder {
        commission(client: "alma-shore", car: "strand-240",
            name: "Contact Patch", need: "The current tires lose their hold on corner exit.",
            category: .wheels, target: 60, reward: 2110, reputation: 5)
    }

    private static func maraBellPaint() -> AlloyOrder {
        commission(client: "mara-bell", car: "oriole-gt",
            name: "Reflected Light", need: "The body needs a distinctive finish under the lights.",
            category: .paint, target: 74, reward: 2830, reputation: 6)
    }

    private static func tobyReedEngine() -> AlloyOrder {
        commission(client: "toby-reed", car: "alden-sport",
            name: "Faster Departure", need: "The standard engine runs out of pull on the longest straight.",
            category: .engine, target: 264, reward: 3106, reputation: 8)
    }

    private static func imaniWestSuspension() -> AlloyOrder {
        commission(client: "imani-west", car: "dartline-gt",
            name: "Steady on Entry", need: "A sharper front response will help with the linked turns.",
            category: .suspension, target: 84, reward: 3280, reputation: 6)
    }

    private static func rhysHaleWheels() -> AlloyOrder {
        commission(client: "rhys-hale", car: "linden-v",
            name: "A Better Footing", need: "More mechanical grip would help in the tight sections.",
            category: .wheels, target: 87, reward: 3505, reputation: 6)
    }

    private static func ninaChoBody() -> AlloyOrder {
        commission(client: "nina-cho", car: "neris-sl",
            name: "Lower Horizon", need: "A more deliberate panel line will help the car stand out.",
            category: .body, target: 91, reward: 3250, reputation: 6)
    }

    private static func leonValePaint() -> AlloyOrder {
        commission(client: "leon-vale", car: "palmer-lt",
            name: "Fresh Coat", need: "A new finish should show off the shape of the panels.",
            category: .paint, target: 75, reward: 1690, reputation: 4)
    }

    private static func cleoParkEngine() -> AlloyOrder {
        commission(client: "cleo-park", car: "crescent-r",
            name: "Overtaking Room", need: "The owner wants room to build speed before the next bend.",
            category: .engine, target: 201, reward: 3856, reputation: 10)
    }

    private static func ashLinSuspension() -> AlloyOrder {
        commission(client: "ash-lin", car: "morrow-s",
            name: "Settled Chassis", need: "The owner wants crisper changes of direction.",
            category: .suspension, target: 58, reward: 2140, reputation: 4)
    }

    private static func tessMercerWheels() -> AlloyOrder {
        commission(client: "tess-mercer", car: "corbel-r",
            name: "Fresh Footprint", need: "The front tires struggle to maintain their line.",
            category: .wheels, target: 74, reward: 1885, reputation: 5)
    }

    private static func orenFoxBody() -> AlloyOrder {
        commission(client: "oren-fox", car: "nocturne-le",
            name: "Sharper Profile", need: "Give the car more presence with a new body component.",
            category: .body, target: 85, reward: 2110, reputation: 5)
    }

    private static func adaSternPaint() -> AlloyOrder {
        commission(client: "ada-stern", car: "fenn-targa",
            name: "Reflected Light", need: "The body needs a distinctive finish under the lights.",
            category: .paint, target: 83, reward: 2335, reputation: 5)
    }

    private static func julesVossEngine() -> AlloyOrder {
        commission(client: "jules-voss", car: "osprey-4s",
            name: "Faster Departure", need: "The standard engine runs out of pull on the longest straight.",
            category: .engine, target: 302, reward: 2590, reputation: 6)
    }

    private static func opalKingSuspension() -> AlloyOrder {
        commission(client: "opal-king", car: "coda-gts",
            name: "Steady on Entry", need: "A sharper front response will help with the linked turns.",
            category: .suspension, target: 84, reward: 2305, reputation: 5)
    }

    private static func beauLaneWheels() -> AlloyOrder {
        commission(client: "beau-lane", car: "ravenport-gt",
            name: "A Better Footing", need: "More mechanical grip would help in the tight sections.",
            category: .wheels, target: 96, reward: 2530, reputation: 5)
    }

    private static func raeDiazBody() -> AlloyOrder {
        commission(client: "rae-diaz", car: "halden-lx",
            name: "Lower Horizon", need: "A more deliberate panel line will help the car stand out.",
            category: .body, target: 76, reward: 2755, reputation: 5)
    }

    private static func ellisGrantPaint() -> AlloyOrder {
        commission(client: "ellis-grant", car: "meridian-sc",
            name: "Fresh Coat", need: "A new finish should show off the shape of the panels.",
            category: .paint, target: 79, reward: 2980, reputation: 6)
    }

    private static func kitFraserEngine() -> AlloyOrder {
        commission(client: "kit-fraser", car: "rowan-ts",
            name: "Overtaking Room", need: "The owner wants room to build speed before the next bend.",
            category: .engine, target: 282, reward: 2860, reputation: 8)
    }

    private static func luzVegaSuspension() -> AlloyOrder {
        commission(client: "luz-vega", car: "sable-touring",
            name: "Settled Chassis", need: "The owner wants crisper changes of direction.",
            category: .suspension, target: 71, reward: 2950, reputation: 6)
    }

    private static func remyFrostWheels() -> AlloyOrder {
        commission(client: "remy-frost", car: "arcus-twin",
            name: "Fresh Footprint", need: "The front tires struggle to maintain their line.",
            category: .wheels, target: 83, reward: 3175, reputation: 6)
    }

    private static func piaWellsBody() -> AlloyOrder {
        commission(client: "pia-wells", car: "mistral-28",
            name: "Sharper Profile", need: "Give the car more presence with a new body component.",
            category: .body, target: 90, reward: 3400, reputation: 6)
    }

    private static func maxCairnPaint() -> AlloyOrder {
        commission(client: "max-cairn", car: "kestrel-rs",
            name: "Reflected Light", need: "The body needs a distinctive finish under the lights.",
            category: .paint, target: 68, reward: 3145, reputation: 6)
    }

    private static func noorDeanEngine() -> AlloyOrder {
        commission(client: "noor-dean", car: "petrel-club",
            name: "Faster Departure", need: "The standard engine runs out of pull on the longest straight.",
            category: .engine, target: 166, reward: 3610, reputation: 10)
    }

    private static func lucaMossSuspension() -> AlloyOrder {
        commission(client: "luca-moss", car: "arcwell-st",
            name: "Steady on Entry", need: "A sharper front response will help with the linked turns.",
            category: .suspension, target: 68, reward: 1810, reputation: 4)
    }

    private static func minaKadeWheels() -> AlloyOrder {
        commission(client: "mina-kade", car: "cairn-18",
            name: "A Better Footing", need: "More mechanical grip would help in the tight sections.",
            category: .wheels, target: 54, reward: 2035, reputation: 4)
    }

    private static func finnPageBody() -> AlloyOrder {
        commission(client: "finn-page", car: "beacon-rx",
            name: "Lower Horizon", need: "A more deliberate panel line will help the car stand out.",
            category: .body, target: 69, reward: 1780, reputation: 4)
    }

    private static func irisYoungPaint() -> AlloyOrder {
        commission(client: "iris-young", car: "dovetail-se",
            name: "Fresh Coat", need: "A new finish should show off the shape of the panels.",
            category: .paint, target: 88, reward: 2005, reputation: 5)
    }

    private static func gusNorthEngine() -> AlloyOrder {
        commission(client: "gus-north", car: "pacer-twin",
            name: "Overtaking Room", need: "The owner wants room to build speed before the next bend.",
            category: .engine, target: 151, reward: 2344, reputation: 5)
    }

    private static func zoeLakeSuspension() -> AlloyOrder {
        commission(client: "zoe-lake", car: "aster-si",
            name: "Settled Chassis", need: "The owner wants crisper changes of direction.",
            category: .suspension, target: 75, reward: 2455, reputation: 5)
    }

    private static func drewFlintWheels() -> AlloyOrder {
        commission(client: "drew-flint", car: "cinder-v8",
            name: "Fresh Footprint", need: "The front tires struggle to maintain their line.",
            category: .wheels, target: 72, reward: 2200, reputation: 5)
    }

    private static func almaShoreBody() -> AlloyOrder {
        commission(client: "alma-shore", car: "tern-rallye",
            name: "Sharper Profile", need: "Give the car more presence with a new body component.",
            category: .body, target: 75, reward: 2425, reputation: 5)
    }

}
