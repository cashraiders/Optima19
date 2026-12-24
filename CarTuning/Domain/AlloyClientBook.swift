import Foundation

enum AlloyClientBook {
    static let all: [AlloyCustomer] = [
        maraBell(), tobyReed(), imaniWest(), rhysHale(),
        ninaCho(), leonVale(), cleoPark(), ashLin(),
        tessMercer(), orenFox(), adaStern(), julesVoss(),
        opalKing(), beauLane(), raeDiaz(), ellisGrant(),
        kitFraser(), luzVega(), remyFrost(), piaWells(),
        maxCairn(), noorDean(), lucaMoss(), minaKade(),
        finnPage(), irisYoung(), gusNorth(), zoeLake(),
        drewFlint(), almaShore(),
    ]

    private static func maraBell() -> AlloyCustomer {
        AlloyCustomer(id: "mara-bell", name: "Mara Bell", trade: "photographer",
            district: "Old Town", interest: "dawn location shoots")
    }

    private static func tobyReed() -> AlloyCustomer {
        AlloyCustomer(id: "toby-reed", name: "Toby Reed", trade: "courier",
            district: "North Pier", interest: "cross-town deliveries")
    }

    private static func imaniWest() -> AlloyCustomer {
        AlloyCustomer(id: "imani-west", name: "Imani West", trade: "ceramicist",
            district: "Kiln Quarter", interest: "the open-studio weekend")
    }

    private static func rhysHale() -> AlloyCustomer {
        AlloyCustomer(id: "rhys-hale", name: "Rhys Hale", trade: "rally navigator",
            district: "Pine Ridge", interest: "the spring hill climb")
    }

    private static func ninaCho() -> AlloyCustomer {
        AlloyCustomer(id: "nina-cho", name: "Nina Cho", trade: "architect",
            district: "Grid District", interest: "the design guild meet")
    }

    private static func leonVale() -> AlloyCustomer {
        AlloyCustomer(id: "leon-vale", name: "Leon Vale", trade: "sound engineer",
            district: "West Hall", interest: "late-night load-outs")
    }

    private static func cleoPark() -> AlloyCustomer {
        AlloyCustomer(id: "cleo-park", name: "Cleo Park", trade: "printmaker",
            district: "Ink Row", interest: "the makers' parade")
    }

    private static func ashLin() -> AlloyCustomer {
        AlloyCustomer(id: "ash-lin", name: "Ash Lin", trade: "bike mechanic",
            district: "Spoke Alley", interest: "weekend trail runs")
    }

    private static func tessMercer() -> AlloyCustomer {
        AlloyCustomer(id: "tess-mercer", name: "Tess Mercer", trade: "archivist",
            district: "Museum Hill", interest: "the heritage tour")
    }

    private static func orenFox() -> AlloyCustomer {
        AlloyCustomer(id: "oren-fox", name: "Oren Fox", trade: "chef",
            district: "Market Street", interest: "the Sunday market")
    }

    private static func adaStern() -> AlloyCustomer {
        AlloyCustomer(id: "ada-stern", name: "Ada Stern", trade: "watchmaker",
            district: "Clock Court", interest: "the precision driving day")
    }

    private static func julesVoss() -> AlloyCustomer {
        AlloyCustomer(id: "jules-voss", name: "Jules Voss", trade: "fabricator",
            district: "Iron Yard", interest: "the machine shop meet")
    }

    private static func opalKing() -> AlloyCustomer {
        AlloyCustomer(id: "opal-king", name: "Opal King", trade: "florist",
            district: "Mill Lane", interest: "early wholesale runs")
    }

    private static func beauLane() -> AlloyCustomer {
        AlloyCustomer(id: "beau-lane", name: "Beau Lane", trade: "ski instructor",
            district: "Summit Park", interest: "the pass opening")
    }

    private static func raeDiaz() -> AlloyCustomer {
        AlloyCustomer(id: "rae-diaz", name: "Rae Diaz", trade: "film editor",
            district: "Frame House", interest: "the cinema club rally")
    }

    private static func ellisGrant() -> AlloyCustomer {
        AlloyCustomer(id: "ellis-grant", name: "Ellis Grant", trade: "cartographer",
            district: "Map Lane", interest: "the county road survey")
    }

    private static func kitFraser() -> AlloyCustomer {
        AlloyCustomer(id: "kit-fraser", name: "Kit Fraser", trade: "piano tuner",
            district: "Concert Row", interest: "intercity appointments")
    }

    private static func luzVega() -> AlloyCustomer {
        AlloyCustomer(id: "luz-vega", name: "Luz Vega", trade: "jeweler",
            district: "Brass Court", interest: "the evening gallery crawl")
    }

    private static func remyFrost() -> AlloyCustomer {
        AlloyCustomer(id: "remy-frost", name: "Remy Frost", trade: "guide",
            district: "Quarry Hill", interest: "the quarry tour")
    }

    private static func piaWells() -> AlloyCustomer {
        AlloyCustomer(id: "pia-wells", name: "Pia Wells", trade: "surveyor",
            district: "Survey Point", interest: "the ridge survey")
    }

    private static func maxCairn() -> AlloyCustomer {
        AlloyCustomer(id: "max-cairn", name: "Max Cairn", trade: "barista",
            district: "Founders Row", interest: "the morning cars meet")
    }

    private static func noorDean() -> AlloyCustomer {
        AlloyCustomer(id: "noor-dean", name: "Noor Dean", trade: "illustrator",
            district: "Book Lane", interest: "the illustration fair")
    }

    private static func lucaMoss() -> AlloyCustomer {
        AlloyCustomer(id: "luca-moss", name: "Luca Moss", trade: "furniture maker",
            district: "Timber Yard", interest: "the cabinetmakers' gathering")
    }

    private static func minaKade() -> AlloyCustomer {
        AlloyCustomer(id: "mina-kade", name: "Mina Kade", trade: "sailmaker",
            district: "Harbor Reach", interest: "the harbor regatta")
    }

    private static func finnPage() -> AlloyCustomer {
        AlloyCustomer(id: "finn-page", name: "Finn Page", trade: "journalist",
            district: "Press Lane", interest: "the road test column")
    }

    private static func irisYoung() -> AlloyCustomer {
        AlloyCustomer(id: "iris-young", name: "Iris Young", trade: "textile designer",
            district: "Loom Quarter", interest: "the fabric exhibition")
    }

    private static func gusNorth() -> AlloyCustomer {
        AlloyCustomer(id: "gus-north", name: "Gus North", trade: "vintage dealer",
            district: "Arcade Row", interest: "the classic trade fair")
    }

    private static func zoeLake() -> AlloyCustomer {
        AlloyCustomer(id: "zoe-lake", name: "Zoe Lake", trade: "choreographer",
            district: "Studio Hill", interest: "the summer opening")
    }

    private static func drewFlint() -> AlloyCustomer {
        AlloyCustomer(id: "drew-flint", name: "Drew Flint", trade: "clock restorer",
            district: "Bell Yard", interest: "the town anniversary")
    }

    private static func almaShore() -> AlloyCustomer {
        AlloyCustomer(id: "alma-shore", name: "Alma Shore", trade: "lighting designer",
            district: "Beacon Row", interest: "the night festival")
    }

}
