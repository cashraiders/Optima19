import Foundation

enum CamberObjectiveBook {
    static let all: [CamberCareerObjective] = [
        bayMates(), testedPair(), periodGarage(), openAirClub(),
        estateDepartment(), pocketCollection(), grandTouringPair(), familyArchive(),
        modelTimeline(), nextGeneration(), spectrumGarage(), sixShapes(),
        rollingArchive(), firstBench(), pairedChassis(), boltOnPower(),
        finishAndForm(), spareShelf(), stockReturn(), tractionPackage(),
        blueprintShift(), allSystems(), twinSpec(), partsLibrary(),
        balancedBench(), topEndDevelopment(), firstHandover(), commissionPortfolio(),
        engineDesk(), springDesk(), wheelDesk(), bodyDesk(),
        paintDesk(), tradeCounter(), premiumDesk(), specHeadroom(),
        fullServiceShop(), regulars(), clientNetwork(), firstTimingSlip(),
        dockAndRunway(), technicalPassport(), touringDistance(), lowGripLog(),
        needleWork(), threeInLine(), sectorGain(), originalBaseline(),
        testFleet(), circuitNotebook(), enduranceLog(), provingGroundSurvey(),
        clubDebut(), firstPennant(), twoVenues(), cleanVictory(),
        teamPair(), racePurse(), doubleHeader(), homologatedEntry(),
        fiveFlags(), rapidTestTeam(), invitationCard(), seriesSweep(),
        championshipGarage(), firstDisplay(), jurySelection(), coachworkRibbon(),
        colorRibbon(), wheelRibbon(), stanceRibbon(), performanceRibbon(),
        testedExhibit(), travelingGallery(), studioPortfolio(), jurorsFavorite(),
        fiveRibbons(), galleryPatron(), firstInvoice(), budgetBench(),
        workshopFloat(), twoLedgers(), earnedEquipment(), fleetTrade(),
        discountLine(), incomeMix(), selfFinanced(), retailArchive(),
        diversifiedShop(), fundedDevelopment(), independentWorks(), firstExpansion(),
        liftTeam(), tradeAccount(), beaconOperator(), detailingRoom(),
        mezzanineFleet(), bulkBuying(), sectorOperator(), boothFinish(),
        integratedWorkshop(), capitalWorks(), testEngineering(), independentCampus(),
    ]
    static let byID = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })

    private static func bayMates() -> CamberCareerObjective {
        CamberCareerObjective(id: "bay-mates", division: .collection, name: "Bay mates",
            instruction: "Add a second personal car with a different body style.", tier: 1) { evidence in
            [
                evidence.garageSize(2),
                evidence.bodyVariety(2)
            ]
        }
    }

    private static func testedPair() -> CamberCareerObjective {
        CamberCareerObjective(id: "tested-pair", division: .collection, name: "Two signatures",
            instruction: "Test the current setup on two different personal models.", tier: 2) { evidence in
            [
                evidence.testedBuilds(2),
                evidence.modelVariety(2)
            ]
        }
    }

    private static func periodGarage() -> CamberCareerObjective {
        CamberCareerObjective(id: "period-garage", division: .collection, name: "Period garage",
            instruction: "Keep a period-correct pair from the eighties and nineties.", tier: 3) { evidence in
            [
                evidence.vintage(1980, 1989, 1),
                evidence.vintage(1990, 1999, 1)
            ]
        }
    }

    private static func openAirClub() -> CamberCareerObjective {
        CamberCareerObjective(id: "open-air-club", division: .collection, name: "Open-air club",
            instruction: "Buy a roadster and complete its first verified test.", tier: 2) { evidence in
            [
                evidence.verifiedInStyle("Roadster", 1),
                evidence.distinctCircuits(1)
            ]
        }
    }

    private static func estateDepartment() -> CamberCareerObjective {
        CamberCareerObjective(id: "estate-department", division: .collection, name: "Estate department",
            instruction: "Test a wagon and run a practical two-car fleet.", tier: 2) { evidence in
            [
                evidence.verifiedInStyle("Wagon", 1),
                evidence.garageSize(2)
            ]
        }
    }

    private static func pocketCollection() -> CamberCareerObjective {
        CamberCareerObjective(id: "pocket-collection", division: .collection, name: "Pocket collection",
            instruction: "Give a hatchback its shakedown and collect two different wheel options.", tier: 2) { evidence in
            [
                evidence.verifiedInStyle("Hatchback", 1),
                evidence.partVariety(.wheels, 2)
            ]
        }
    }

    private static func grandTouringPair() -> CamberCareerObjective {
        CamberCareerObjective(id: "grand-touring-pair", division: .collection, name: "Grand touring pair",
            instruction: "Put a tested coupe and a tested fastback in adjacent bays.", tier: 4) { evidence in
            [
                evidence.verifiedInStyle("Coupe", 1),
                evidence.verifiedInStyle("Fastback", 1)
            ]
        }
    }

    private static func familyArchive() -> CamberCareerObjective {
        CamberCareerObjective(id: "family-archive", division: .collection, name: "Family archive",
            instruction: "Assemble a sedan collection that spans at least fifteen model years across the garage.", tier: 3) { evidence in
            [
                evidence.bodyStyle("Sedan", 2),
                evidence.yearSpan(15)
            ]
        }
    }

    private static func modelTimeline() -> CamberCareerObjective {
        CamberCareerObjective(id: "model-timeline", division: .collection, name: "Model timeline",
            instruction: "Document changing car design across three different decades.", tier: 3) { evidence in
            [
                evidence.decades(3),
                evidence.modelVariety(3)
            ]
        }
    }

    private static func nextGeneration() -> CamberCareerObjective {
        CamberCareerObjective(id: "next-generation", division: .collection, name: "Next generation",
            instruction: "Build a fleet with a recent chassis and a much earlier stablemate.", tier: 3) { evidence in
            [
                evidence.vintage(2010, 2020, 1),
                evidence.yearSpan(25)
            ]
        }
    }

    private static func spectrumGarage() -> CamberCareerObjective {
        CamberCareerObjective(id: "spectrum-garage", division: .collection, name: "Spectrum garage",
            instruction: "Present four different finishes across four personal projects.", tier: 4) { evidence in
            [
                evidence.finishVariety(4),
                evidence.garageSize(4)
            ]
        }
    }

    private static func sixShapes() -> CamberCareerObjective {
        CamberCareerObjective(id: "six-shapes", division: .collection, name: "Six shapes",
            instruction: "Expand the garage until each of the six body styles has a place.", tier: 5) { evidence in
            [
                evidence.bodyVariety(6),
                evidence.modelVariety(6)
            ]
        }
    }

    private static func rollingArchive() -> CamberCareerObjective {
        CamberCareerObjective(id: "rolling-archive", division: .collection, name: "Rolling archive",
            instruction: "Put a valuable personal collection to work on the proving ground.", tier: 5) { evidence in
            [
                evidence.carCollectionValue(45000),
                evidence.testedBuilds(4)
            ]
        }
    }

    private static func firstBench() -> CamberCareerObjective {
        CamberCareerObjective(id: "first-bench", division: .engineering, name: "First bench",
            instruction: "Fit an aftermarket part and take the revised setup out for a lap.", tier: 1) { evidence in
            [
                evidence.history("fits", "Aftermarket installations", 1),
                evidence.history("laps", "Timed laps", 1)
            ]
        }
    }

    private static func pairedChassis() -> CamberCareerObjective {
        CamberCareerObjective(id: "paired-chassis", division: .engineering, name: "Contact and control",
            instruction: "Fit both suspension and wheels on one personal project.", tier: 1) { evidence in
            [
                evidence.equipmentPair(.suspension, .wheels, 1),
                evidence.catalogDepth(2)
            ]
        }
    }

    private static func boltOnPower() -> CamberCareerObjective {
        CamberCareerObjective(id: "bolt-on-power", division: .engineering, name: "Bolt-on power",
            instruction: "Raise a personal car above its factory output and record a timed lap.", tier: 2) { evidence in
            [
                evidence.maximumGain(\.power, name: "Power", target: 16),
                evidence.testedBuilds(1)
            ]
        }
    }

    private static func finishAndForm() -> CamberCareerObjective {
        CamberCareerObjective(id: "finish-and-form", division: .engineering, name: "Finish and form",
            instruction: "Match a body kit and an aftermarket finish on the same personal car.", tier: 2) { evidence in
            [
                evidence.equipmentPair(.body, .paint, 1),
                evidence.maximumGain(\.style, name: "Style", target: 8)
            ]
        }
    }

    private static func spareShelf() -> CamberCareerObjective {
        CamberCareerObjective(id: "spare-shelf", division: .engineering, name: "Spare shelf",
            instruction: "Build up a shelf of alternatives and refit one part you already own.", tier: 2) { evidence in
            [
                evidence.spareChoices(2),
                evidence.history("refits", "Free refits of owned parts", 1)
            ]
        }
    }

    private static func stockReturn() -> CamberCareerObjective {
        CamberCareerObjective(id: "stock-return", division: .engineering, name: "Return to stock",
            instruction: "Restore a factory system and present a tested personal car in stock trim.", tier: 2) { evidence in
            [
                evidence.history("restorations", "Factory restorations", 1),
                evidence.stockVerified(1)
            ]
        }
    }

    private static func tractionPackage() -> CamberCareerObjective {
        CamberCareerObjective(id: "traction-package", division: .engineering, name: "Traction package",
            instruction: "Improve both grip and turn-in across your personal builds.", tier: 3) { evidence in
            [
                evidence.maximumGain(\.grip, name: "Grip", target: 12),
                evidence.maximumGain(\.handling, name: "Handling", target: 10)
            ]
        }
    }

    private static func blueprintShift() -> CamberCareerObjective {
        CamberCareerObjective(id: "blueprint-shift", division: .engineering, name: "Blueprint shift",
            instruction: "Fit a changed plan in Build Studio and verify a tuned personal project.", tier: 2) { evidence in
            [
                evidence.history("blueprints", "Blueprints installed", 1),
                evidence.modifiedCategories(1),
                evidence.testedBuilds(1)
            ]
        }
    }

    private static func allSystems() -> CamberCareerObjective {
        CamberCareerObjective(id: "all-systems", division: .engineering, name: "Systems integration",
            instruction: "Use all five tuning categories on a personal project and complete a full-build lap.", tier: 4) { evidence in
            [
                evidence.modifiedCategories(5),
                evidence.history("full-build-laps", "Laps with all five systems fitted", 1)
            ]
        }
    }

    private static func twinSpec() -> CamberCareerObjective {
        CamberCareerObjective(id: "twin-spec", division: .engineering, name: "Twin specification",
            instruction: "Build two personal cars to a balanced power and handling brief.", tier: 4) { evidence in
            [
                evidence.matchingPerformance(hp: 210, grip: 65, handling: 65, count: 2),
                evidence.testedBuilds(2)
            ]
        }
    }

    private static func partsLibrary() -> CamberCareerObjective {
        CamberCareerObjective(id: "parts-library", division: .engineering, name: "Parts library",
            instruction: "Collect designs across all five catalogs and maintain a deep inventory on one project.", tier: 4) { evidence in
            [
                evidence.catalogDepth(5),
                evidence.partsInCollection(15),
                evidence.partsOnOneProject(6)
            ]
        }
    }

    private static func balancedBench() -> CamberCareerObjective {
        CamberCareerObjective(id: "balanced-bench", division: .engineering, name: "Balanced bench",
            instruction: "Prepare a car that clears all three chassis and presentation targets.", tier: 4) { evidence in
            [
                evidence.allRounder(75, 1),
                evidence.equipmentPair(.suspension, .wheels, 1)
            ]
        }
    }

    private static func topEndDevelopment() -> CamberCareerObjective {
        CamberCareerObjective(id: "top-end-development", division: .engineering, name: "Top-end development",
            instruction: "Combine a high-output build with a repeatable body of testing.", tier: 5) { evidence in
            [
                evidence.highestPower(350),
                evidence.multiCircuitBuild(5),
                evidence.partVariety(.engine, 3)
            ]
        }
    }

    private static func firstHandover() -> CamberCareerObjective {
        CamberCareerObjective(id: "first-handover", division: .clients, name: "First handover",
            instruction: "Finish a commissioned car, including its verification lap.", tier: 1) { evidence in
            [
                evidence.uniqueBriefs(1),
                evidence.collected("clients", "Clients in the new service log", 1)
            ]
        }
    }

    private static func commissionPortfolio() -> CamberCareerObjective {
        CamberCareerObjective(id: "commission-portfolio", division: .clients, name: "Commission portfolio",
            instruction: "Deliver work for three customers across two tuning disciplines.", tier: 2) { evidence in
            [
                evidence.clientsServed(3),
                evidence.serviceBreadth(2)
            ]
        }
    }

    private static func engineDesk() -> CamberCareerObjective {
        CamberCareerObjective(id: "engine-desk", division: .clients, name: "Engine desk",
            instruction: "Complete different engine commissions and build a catalog of alternative engines.", tier: 2) { evidence in
            [
                evidence.orderDiscipline(.engine, 2),
                evidence.partVariety(.engine, 2)
            ]
        }
    }

    private static func springDesk() -> CamberCareerObjective {
        CamberCareerObjective(id: "spring-desk", division: .clients, name: "Spring desk",
            instruction: "Turn a pair of suspension briefs into verified handovers.", tier: 2) { evidence in
            [
                evidence.orderDiscipline(.suspension, 2),
                evidence.history("client-tests", "Client verification laps", 2)
            ]
        }
    }

    private static func wheelDesk() -> CamberCareerObjective {
        CamberCareerObjective(id: "wheel-desk", division: .clients, name: "Wheel desk",
            instruction: "Meet tire and wheel targets for two different briefs.", tier: 2) { evidence in
            [
                evidence.orderDiscipline(.wheels, 2),
                evidence.partVariety(.wheels, 2)
            ]
        }
    }

    private static func bodyDesk() -> CamberCareerObjective {
        CamberCareerObjective(id: "body-desk", division: .clients, name: "Coachwork desk",
            instruction: "Deliver two distinct bodywork orders and collect alternatives for the next job.", tier: 3) { evidence in
            [
                evidence.orderDiscipline(.body, 2),
                evidence.partVariety(.body, 2)
            ]
        }
    }

    private static func paintDesk() -> CamberCareerObjective {
        CamberCareerObjective(id: "paint-desk", division: .clients, name: "Paint desk",
            instruction: "Deliver commissioned finishes and keep a small paint catalog.", tier: 3) { evidence in
            [
                evidence.orderDiscipline(.paint, 2),
                evidence.partVariety(.paint, 3)
            ]
        }
    }

    private static func tradeCounter() -> CamberCareerObjective {
        CamberCareerObjective(id: "trade-counter", division: .clients, name: "Trade counter",
            instruction: "Work with several chassis families and finish four different client briefs.", tier: 3) { evidence in
            [
                evidence.deliveryBodies(3),
                evidence.uniqueBriefs(4)
            ]
        }
    }

    private static func premiumDesk() -> CamberCareerObjective {
        CamberCareerObjective(id: "premium-desk", division: .clients, name: "Premium desk",
            instruction: "Secure a higher-paying commission and build a profitable client pipeline.", tier: 3) { evidence in
            [
                evidence.highValueOrders(2200, 1),
                evidence.accountVolume(.commissions, 6500)
            ]
        }
    }

    private static func specHeadroom() -> CamberCareerObjective {
        CamberCareerObjective(id: "spec-headroom", division: .clients, name: "Specification headroom",
            instruction: "Deliver a client car exceeding its requested stat by at least five points.", tier: 3) { evidence in
            [
                evidence.history("brief-margin", "Largest margin above a client target", 5),
                evidence.uniqueBriefs(1)
            ]
        }
    }

    private static func fullServiceShop() -> CamberCareerObjective {
        CamberCareerObjective(id: "full-service-shop", division: .clients, name: "Full-service shop",
            instruction: "Deliver a brief in every tuning category and serve five customers.", tier: 4) { evidence in
            [
                evidence.serviceBreadth(5),
                evidence.clientsServed(5)
            ]
        }
    }

    private static func regulars() -> CamberCareerObjective {
        CamberCareerObjective(id: "regulars", division: .clients, name: "Regular customers",
            instruction: "Complete distinct return commissions for two clients.", tier: 4) { evidence in
            [
                evidence.repeatCustomers(2, 2),
                evidence.deliveryBodies(3)
            ]
        }
    }

    private static func clientNetwork() -> CamberCareerObjective {
        CamberCareerObjective(id: "client-network", division: .clients, name: "Client network",
            instruction: "Establish a wider customer base and sign off an extensive set of briefs.", tier: 5) { evidence in
            [
                evidence.clientsServed(12),
                evidence.uniqueBriefs(16),
                evidence.accountVolume(.commissions, 30000)
            ]
        }
    }

    private static func firstTimingSlip() -> CamberCareerObjective {
        CamberCareerObjective(id: "first-timing-slip", division: .circuits, name: "First timing slip",
            instruction: "Finish a test session and collect its timing fee.", tier: 1) { evidence in
            [
                evidence.history("practice", "Completed test sessions", 1),
                evidence.accountVolume(.testing, 1)
            ]
        }
    }

    private static func dockAndRunway() -> CamberCareerObjective {
        CamberCareerObjective(id: "dock-and-runway", division: .circuits, name: "Flowing layouts",
            instruction: "Log a flowing circuit and accumulate five kilometers of timed driving.", tier: 1) { evidence in
            [
                evidence.flowingVenues(1),
                evidence.distance(5)
            ]
        }
    }

    private static func technicalPassport() -> CamberCareerObjective {
        CamberCareerObjective(id: "technical-passport", division: .circuits, name: "Technical passport",
            instruction: "Visit two tight circuits and record at least twenty corner passages.", tier: 2) { evidence in
            [
                evidence.technicalVenues(2),
                evidence.history("corners", "Corners completed", 20)
            ]
        }
    }

    private static func touringDistance() -> CamberCareerObjective {
        CamberCareerObjective(id: "touring-distance", division: .circuits, name: "Touring distance",
            instruction: "Take a long layout and pass twenty timed kilometers.", tier: 2) { evidence in
            [
                evidence.longVenues(1),
                evidence.distance(20)
            ]
        }
    }

    private static func lowGripLog() -> CamberCareerObjective {
        CamberCareerObjective(id: "low-grip-log", division: .circuits, name: "Low-grip log",
            instruction: "Sample three low-traction venues and complete five test sessions.", tier: 3) { evidence in
            [
                evidence.looseVenues(3),
                evidence.history("practice", "Completed test sessions", 5)
            ]
        }
    }

    private static func needleWork() -> CamberCareerObjective {
        CamberCareerObjective(id: "needle-work", division: .circuits, name: "Needle work",
            instruction: "Make one clean lap and post an average precision of at least sixty percent.", tier: 2) { evidence in
            [
                evidence.history("clean-laps", "Laps with at least 85% precision", 1),
                evidence.averagePrecision(60)
            ]
        }
    }

    private static func threeInLine() -> CamberCareerObjective {
        CamberCareerObjective(id: "three-in-line", division: .circuits, name: "Three in line",
            instruction: "Set a streak of three clean laps and log more than one layout.", tier: 3) { evidence in
            [
                evidence.history("longest-clean-streak", "Longest clean-lap streak", 3),
                evidence.distinctCircuits(2)
            ]
        }
    }

    private static func sectorGain() -> CamberCareerObjective {
        CamberCareerObjective(id: "sector-gain", division: .circuits, name: "Time found",
            instruction: "Beat a project’s personal best and gain at least half a second on a lap.", tier: 2) { evidence in
            [
                evidence.history("improvements", "Improved personal bests", 1),
                evidence.history("biggest-gain-cs", "Largest improvement in hundredths", 50)
            ]
        }
    }

    private static func originalBaseline() -> CamberCareerObjective {
        CamberCareerObjective(id: "original-baseline", division: .circuits, name: "Original baseline",
            instruction: "Log an unmodified baseline and a later personal best improvement.", tier: 2) { evidence in
            [
                evidence.history("factory-laps", "Factory-spec laps", 1),
                evidence.history("improvements", "Improved personal bests", 1)
            ]
        }
    }

    private static func testFleet() -> CamberCareerObjective {
        CamberCareerObjective(id: "test-fleet", division: .circuits, name: "Test fleet",
            instruction: "Time three different car models in at least two body styles.", tier: 3) { evidence in
            [
                evidence.collected("timed-models", "Models driven on track", 3),
                evidence.collected("timed-styles", "Body styles timed", 2)
            ]
        }
    }

    private static func circuitNotebook() -> CamberCareerObjective {
        CamberCareerObjective(id: "circuit-notebook", division: .circuits, name: "Circuit notebook",
            instruction: "Map eight venues including two high-speed layouts and two technical ones.", tier: 4) { evidence in
            [
                evidence.distinctCircuits(8),
                evidence.flowingVenues(2),
                evidence.technicalVenues(2)
            ]
        }
    }

    private static func enduranceLog() -> CamberCareerObjective {
        CamberCareerObjective(id: "endurance-log", division: .circuits, name: "Endurance log",
            instruction: "Cover one hundred kilometers and visit four long circuits.", tier: 4) { evidence in
            [
                evidence.distance(100),
                evidence.longVenues(4)
            ]
        }
    }

    private static func provingGroundSurvey() -> CamberCareerObjective {
        CamberCareerObjective(id: "proving-ground-survey", division: .circuits, name: "Proving-ground survey",
            instruction: "Record a lap at every circuit in the proving ground catalog.", tier: 5) { evidence in
            [
                evidence.distinctCircuits(36),
                evidence.looseVenues(5),
                evidence.technicalVenues(5)
            ]
        }
    }

    private static func clubDebut() -> CamberCareerObjective {
        CamberCareerObjective(id: "club-debut", division: .competition, name: "Club debut",
            instruction: "Enter a race and collect your first competition income.", tier: 1) { evidence in
            [
                evidence.history("races", "Race starts", 1),
                evidence.accountVolume(.racing, 1)
            ]
        }
    }

    private static func firstPennant() -> CamberCareerObjective {
        CamberCareerObjective(id: "first-pennant", division: .competition, name: "First pennant",
            instruction: "Beat a race target and bank its purse.", tier: 1) { evidence in
            [
                evidence.raceTitles(1),
                evidence.accountVolume(.racing, 500)
            ]
        }
    }

    private static func twoVenues() -> CamberCareerObjective {
        CamberCareerObjective(id: "two-venues", division: .competition, name: "Traveling winner",
            instruction: "Earn race victories at two venues and log three circuits overall.", tier: 2) { evidence in
            [
                evidence.winningVenues(2),
                evidence.distinctCircuits(3)
            ]
        }
    }

    private static func cleanVictory() -> CamberCareerObjective {
        CamberCareerObjective(id: "clean-victory", division: .competition, name: "Clean victory",
            instruction: "Beat a race target with at least 85% shift precision.", tier: 2) { evidence in
            [
                evidence.history("clean-wins", "Clean race wins", 1),
                evidence.raceTitles(1)
            ]
        }
    }

    private static func teamPair() -> CamberCareerObjective {
        CamberCareerObjective(id: "team-pair", division: .competition, name: "Team pair",
            instruction: "Win with two different models and develop more than one personal car.", tier: 3) { evidence in
            [
                evidence.collected("winning-models", "Winning car models", 2),
                evidence.garageSize(2)
            ]
        }
    }

    private static func racePurse() -> CamberCareerObjective {
        CamberCareerObjective(id: "race-purse", division: .competition, name: "Purse account",
            instruction: "Gross five thousand credits from racing and collect three race titles.", tier: 3) { evidence in
            [
                evidence.accountVolume(.racing, 5000),
                evidence.raceTitles(3)
            ]
        }
    }

    private static func doubleHeader() -> CamberCareerObjective {
        CamberCareerObjective(id: "double-header", division: .competition, name: "Double-header",
            instruction: "Win both races at one venue and build a workshop reputation of 22.", tier: 3) { evidence in
            [
                evidence.dualRaceVenues(1),
                evidence.reputation(22)
            ]
        }
    }

    private static func homologatedEntry() -> CamberCareerObjective {
        CamberCareerObjective(id: "homologated-entry", division: .competition, name: "Homologated entry",
            instruction: "Win a reputation-gated race and prepare an uprated personal car.", tier: 3) { evidence in
            [
                evidence.advancedWins(20, 1),
                evidence.maximumGain(\.power, name: "Power", target: 16)
            ]
        }
    }

    private static func fiveFlags() -> CamberCareerObjective {
        CamberCareerObjective(id: "five-flags", division: .competition, name: "Five flags",
            instruction: "Win at five venues and set a clean-lap streak of two.", tier: 4) { evidence in
            [
                evidence.winningVenues(5),
                evidence.history("longest-clean-streak", "Longest clean-lap streak", 2)
            ]
        }
    }

    private static func rapidTestTeam() -> CamberCareerObjective {
        CamberCareerObjective(id: "rapid-test-team", division: .competition, name: "Rapid test team",
            instruction: "Set a competitive lap with a top career average speed of 125 km/h.", tier: 3) { evidence in
            [
                evidence.history("pace-kph", "Highest average lap speed in km/h", 125),
                evidence.raceTitles(2)
            ]
        }
    }

    private static func invitationCard() -> CamberCareerObjective {
        CamberCareerObjective(id: "invitation-card", division: .competition, name: "Invitation card",
            instruction: "Win two races with high reputation requirements and earn five titles overall.", tier: 4) { evidence in
            [
                evidence.advancedWins(40, 2),
                evidence.raceTitles(5)
            ]
        }
    }

    private static func seriesSweep() -> CamberCareerObjective {
        CamberCareerObjective(id: "series-sweep", division: .competition, name: "Series sweep",
            instruction: "Sweep both races on three circuits and drive at least sixty kilometers.", tier: 5) { evidence in
            [
                evidence.dualRaceVenues(3),
                evidence.distance(60)
            ]
        }
    }

    private static func championshipGarage() -> CamberCareerObjective {
        CamberCareerObjective(id: "championship-garage", division: .competition, name: "Championship garage",
            instruction: "Collect twelve titles, three clean victories and a six-venue winning record.", tier: 5) { evidence in
            [
                evidence.raceTitles(12),
                evidence.history("clean-wins", "Clean race wins", 3),
                evidence.winningVenues(6)
            ]
        }
    }

    private static func firstDisplay() -> CamberCareerObjective {
        CamberCareerObjective(id: "first-display", division: .exhibitions, name: "First display",
            instruction: "Present a build at an exhibition and obtain a judging score.", tier: 1) { evidence in
            [
                evidence.history("show-entries", "Judged entries", 1),
                evidence.bestShow(1)
            ]
        }
    }

    private static func jurySelection() -> CamberCareerObjective {
        CamberCareerObjective(id: "jury-selection", division: .exhibitions, name: "Jury selection",
            instruction: "Meet a judging target and receive the exhibition prize.", tier: 1) { evidence in
            [
                evidence.exhibitionTitles(1),
                evidence.accountVolume(.exhibitions, 1)
            ]
        }
    }

    private static func coachworkRibbon() -> CamberCareerObjective {
        CamberCareerObjective(id: "coachwork-ribbon", division: .exhibitions, name: "Coachwork ribbon",
            instruction: "Win a bodywork exhibition and own at least one bodywork option.", tier: 2) { evidence in
            [
                evidence.showCategory(.body, 1),
                evidence.partVariety(.body, 1)
            ]
        }
    }

    private static func colorRibbon() -> CamberCareerObjective {
        CamberCareerObjective(id: "color-ribbon", division: .exhibitions, name: "Color ribbon",
            instruction: "Win a paint exhibition and collect several different finishes.", tier: 2) { evidence in
            [
                evidence.showCategory(.paint, 1),
                evidence.partVariety(.paint, 2)
            ]
        }
    }

    private static func wheelRibbon() -> CamberCareerObjective {
        CamberCareerObjective(id: "wheel-ribbon", division: .exhibitions, name: "Wheel ribbon",
            instruction: "Win a wheel exhibition and build an inventory of alternative wheels.", tier: 2) { evidence in
            [
                evidence.showCategory(.wheels, 1),
                evidence.partVariety(.wheels, 2)
            ]
        }
    }

    private static func stanceRibbon() -> CamberCareerObjective {
        CamberCareerObjective(id: "stance-ribbon", division: .exhibitions, name: "Stance ribbon",
            instruction: "Win a suspension exhibition with a well-equipped personal garage.", tier: 3) { evidence in
            [
                evidence.showCategory(.suspension, 1),
                evidence.equipmentPair(.suspension, .wheels, 1)
            ]
        }
    }

    private static func performanceRibbon() -> CamberCareerObjective {
        CamberCareerObjective(id: "performance-ribbon", division: .exhibitions, name: "Performance ribbon",
            instruction: "Win an engine exhibition and record meaningful power gains in the garage.", tier: 3) { evidence in
            [
                evidence.showCategory(.engine, 1),
                evidence.maximumGain(\.power, name: "Power", target: 25)
            ]
        }
    }

    private static func testedExhibit() -> CamberCareerObjective {
        CamberCareerObjective(id: "tested-exhibit", division: .exhibitions, name: "Tested exhibit",
            instruction: "Verify a road-ready personal build with a style rating of at least 75.", tier: 3) { evidence in
            [
                evidence.certifiedStyle(75, count: 1),
                evidence.exhibitionTitles(1)
            ]
        }
    }

    private static func travelingGallery() -> CamberCareerObjective {
        CamberCareerObjective(id: "traveling-gallery", division: .exhibitions, name: "Traveling gallery",
            instruction: "Present at four different exhibitions with at least two models.", tier: 3) { evidence in
            [
                evidence.collected("shows-entered", "Exhibitions entered", 4),
                evidence.collected("displayed-models", "Models presented", 2)
            ]
        }
    }

    private static func studioPortfolio() -> CamberCareerObjective {
        CamberCareerObjective(id: "studio-portfolio", division: .exhibitions, name: "Studio portfolio",
            instruction: "Win with more than one chassis and earn awards in three specialties.", tier: 4) { evidence in
            [
                evidence.collected("winning-exhibits", "Winning exhibit models", 2),
                evidence.exhibitionSpecialties(3)
            ]
        }
    }

    private static func jurorsFavorite() -> CamberCareerObjective {
        CamberCareerObjective(id: "jurors-favorite", division: .exhibitions, name: "Jurors’ favorite",
            instruction: "Post a score of 85 or better at two winning exhibitions.", tier: 4) { evidence in
            [
                evidence.winningScores(85, 2),
                evidence.exhibitionTitles(2)
            ]
        }
    }

    private static func fiveRibbons() -> CamberCareerObjective {
        CamberCareerObjective(id: "five-ribbons", division: .exhibitions, name: "Five ribbons",
            instruction: "Collect a winner’s ribbon in every judging category.", tier: 5) { evidence in
            [
                evidence.exhibitionSpecialties(5),
                evidence.exhibitionTitles(5)
            ]
        }
    }

    private static func galleryPatron() -> CamberCareerObjective {
        CamberCareerObjective(id: "gallery-patron", division: .exhibitions, name: "Gallery patron",
            instruction: "Earn a substantial exhibition purse and preserve three high-scoring wins.", tier: 5) { evidence in
            [
                evidence.accountVolume(.exhibitions, 10000),
                evidence.winningScores(90, 3),
                evidence.bestShow(95)
            ]
        }
    }

    private static func firstInvoice() -> CamberCareerObjective {
        CamberCareerObjective(id: "first-invoice", division: .finance, name: "First invoice",
            instruction: "Cover a first parts invoice and bring in your first test fee.", tier: 1) { evidence in
            [
                evidence.accountVolume(.parts, 1),
                evidence.accountVolume(.testing, 1)
            ]
        }
    }

    private static func budgetBench() -> CamberCareerObjective {
        CamberCareerObjective(id: "budget-bench", division: .finance, name: "Budget bench",
            instruction: "Source three different parts priced at 900 credits or less.", tier: 2) { evidence in
            [
                evidence.budgetFinds(900, 3),
                evidence.partsInCollection(3)
            ]
        }
    }

    private static func workshopFloat() -> CamberCareerObjective {
        CamberCareerObjective(id: "workshop-float", division: .finance, name: "Workshop float",
            instruction: "Keep 13,000 credits on hand after accepting a paid client handover.", tier: 2) { evidence in
            [
                evidence.savings(13000),
                evidence.accountVolume(.commissions, 1)
            ]
        }
    }

    private static func twoLedgers() -> CamberCareerObjective {
        CamberCareerObjective(id: "two-ledgers", division: .finance, name: "Two ledgers",
            instruction: "Get paid by both a client and a race organizer.", tier: 2) { evidence in
            [
                evidence.accountVolume(.commissions, 1),
                evidence.accountVolume(.racing, 1)
            ]
        }
    }

    private static func earnedEquipment() -> CamberCareerObjective {
        CamberCareerObjective(id: "earned-equipment", division: .finance, name: "Earned equipment",
            instruction: "Fund a parts bench through timed sessions and competition entries.", tier: 2) { evidence in
            [
                evidence.fundedSession(1800),
                evidence.accountVolume(.parts, 1000)
            ]
        }
    }

    private static func fleetTrade() -> CamberCareerObjective {
        CamberCareerObjective(id: "fleet-trade", division: .finance, name: "Fleet trade",
            instruction: "Sell a personal project and reinvest in the vehicle pool.", tier: 2) { evidence in
            [
                evidence.history("sales", "Personal vehicles sold", 1),
                evidence.accountVolume(.chassis, 1)
            ]
        }
    }

    private static func discountLine() -> CamberCareerObjective {
        CamberCareerObjective(id: "discount-line", division: .finance, name: "Discount line",
            instruction: "Save at least one hundred credits through the supply facility.", tier: 3) { evidence in
            [
                evidence.history("supplier-savings", "Supplier discounts earned", 100),
                evidence.facilityTier(.supply, title: "Supply", target: 1)
            ]
        }
    }

    private static func incomeMix() -> CamberCareerObjective {
        CamberCareerObjective(id: "income-mix", division: .finance, name: "Income mix",
            instruction: "Bring money into the shop from three different operating activities.", tier: 3) { evidence in
            [
                evidence.revenueSources(3),
                evidence.tradingProfit(1500)
            ]
        }
    }

    private static func selfFinanced() -> CamberCareerObjective {
        CamberCareerObjective(id: "self-financed", division: .finance, name: "Self-financed shop",
            instruction: "Build a positive operating margin and maintain a strong cash balance.", tier: 3) { evidence in
            [
                evidence.tradingProfit(4000),
                evidence.savings(15000)
            ]
        }
    }

    private static func retailArchive() -> CamberCareerObjective {
        CamberCareerObjective(id: "retail-archive", division: .finance, name: "Retail archive",
            instruction: "Buy eight different part designs and keep spending below an earned cash reserve.", tier: 3) { evidence in
            [
                evidence.partsInCollection(8),
                evidence.savings(14000)
            ]
        }
    }

    private static func diversifiedShop() -> CamberCareerObjective {
        CamberCareerObjective(id: "diversified-shop", division: .finance, name: "Diversified shop",
            instruction: "Earn income in all five operating accounts, including vehicle resale.", tier: 4) { evidence in
            [
                evidence.revenueSources(5),
                evidence.accountVolume(.trade, 1)
            ]
        }
    }

    private static func fundedDevelopment() -> CamberCareerObjective {
        CamberCareerObjective(id: "funded-development", division: .finance, name: "Funded development",
            instruction: "Invest in both chassis and facilities while maintaining a cash reserve.", tier: 4) { evidence in
            [
                evidence.accountVolume(.chassis, 10000),
                evidence.workshopInvestments(5000),
                evidence.savings(15000)
            ]
        }
    }

    private static func independentWorks() -> CamberCareerObjective {
        CamberCareerObjective(id: "independent-works", division: .finance, name: "Independent works",
            instruction: "Reach 20,000 credits in operating profit, excluding career grants.", tier: 5) { evidence in
            [
                evidence.tradingProfit(20000),
                evidence.revenueSources(4),
                evidence.reputation(35)
            ]
        }
    }

    private static func firstExpansion() -> CamberCareerObjective {
        CamberCareerObjective(id: "first-expansion", division: .facilities, name: "First expansion",
            instruction: "Install a facility upgrade and put its new capacity to use in the workshop.", tier: 1) { evidence in
            [
                evidence.upgradedStations(1),
                evidence.history("laps", "Completed track sessions", 1)
            ]
        }
    }

    private static func liftTeam() -> CamberCareerObjective {
        CamberCareerObjective(id: "lift-team", division: .facilities, name: "Lift team",
            instruction: "Add a garage lift and occupy two personal bays.", tier: 2) { evidence in
            [
                evidence.facilityTier(.lift, title: "Lift", target: 1),
                evidence.garageSize(2)
            ]
        }
    }

    private static func tradeAccount() -> CamberCareerObjective {
        CamberCareerObjective(id: "trade-account", division: .facilities, name: "Supplier account",
            instruction: "Open trade terms and buy a discounted part.", tier: 2) { evidence in
            [
                evidence.facilityTier(.supply, title: "Supply", target: 1),
                evidence.history("supplier-savings", "Supplier discounts earned", 1)
            ]
        }
    }

    private static func beaconOperator() -> CamberCareerObjective {
        CamberCareerObjective(id: "beacon-operator", division: .facilities, name: "Beacon operator",
            instruction: "Install a timing beacon and collect test fees.", tier: 2) { evidence in
            [
                evidence.facilityTier(.telemetry, title: "Telemetry", target: 1),
                evidence.accountVolume(.testing, 125)
            ]
        }
    }

    private static func detailingRoom() -> CamberCareerObjective {
        CamberCareerObjective(id: "detailing-room", division: .facilities, name: "Detailing room",
            instruction: "Open a detailing bench and present a car to a judging panel.", tier: 2) { evidence in
            [
                evidence.facilityTier(.studio, title: "Studio", target: 1),
                evidence.history("show-entries", "Judged entries", 1)
            ]
        }
    }

    private static func mezzanineFleet() -> CamberCareerObjective {
        CamberCareerObjective(id: "mezzanine-fleet", division: .facilities, name: "Mezzanine fleet",
            instruction: "Install the second lift tier and house four personal projects.", tier: 3) { evidence in
            [
                evidence.facilityTier(.lift, title: "Lift", target: 2),
                evidence.garageSize(4)
            ]
        }
    }

    private static func bulkBuying() -> CamberCareerObjective {
        CamberCareerObjective(id: "bulk-buying", division: .facilities, name: "Bulk buying",
            instruction: "Open tier-two trade terms and collect a dozen part designs.", tier: 3) { evidence in
            [
                evidence.facilityTier(.supply, title: "Supply", target: 2),
                evidence.partsInCollection(12)
            ]
        }
    }

    private static func sectorOperator() -> CamberCareerObjective {
        CamberCareerObjective(id: "sector-operator", division: .facilities, name: "Sector operator",
            instruction: "Combine tier-two telemetry with five test sessions and a clean lap.", tier: 3) { evidence in
            [
                evidence.facilityTier(.telemetry, title: "Telemetry", target: 2),
                evidence.history("practice", "Completed test sessions", 5),
                evidence.history("clean-laps", "Clean laps", 1)
            ]
        }
    }

    private static func boothFinish() -> CamberCareerObjective {
        CamberCareerObjective(id: "booth-finish", division: .facilities, name: "Booth finish",
            instruction: "Open the second studio tier and win a paint exhibition.", tier: 3) { evidence in
            [
                evidence.facilityTier(.studio, title: "Studio", target: 2),
                evidence.showCategory(.paint, 1)
            ]
        }
    }

    private static func integratedWorkshop() -> CamberCareerObjective {
        CamberCareerObjective(id: "integrated-workshop", division: .facilities, name: "Integrated workshop",
            instruction: "Activate all four facility families and run a five-system personal build.", tier: 4) { evidence in
            [
                evidence.upgradedStations(4),
                evidence.modifiedCategories(5)
            ]
        }
    }

    private static func capitalWorks() -> CamberCareerObjective {
        CamberCareerObjective(id: "capital-works", division: .facilities, name: "Capital works",
            instruction: "Put 20,000 credits into permanent workshop equipment and establish a client portfolio.", tier: 4) { evidence in
            [
                evidence.workshopInvestments(20000),
                evidence.uniqueBriefs(6)
            ]
        }
    }

    private static func testEngineering() -> CamberCareerObjective {
        CamberCareerObjective(id: "test-engineering", division: .facilities, name: "Test engineering",
            instruction: "Reach telemetry tier three and confirm personal bests across multiple circuits.", tier: 4) { evidence in
            [
                evidence.facilityTier(.telemetry, title: "Telemetry", target: 3),
                evidence.multiCircuitBuild(6)
            ]
        }
    }

    private static func independentCampus() -> CamberCareerObjective {
        CamberCareerObjective(id: "independent-campus", division: .facilities, name: "Independent campus",
            instruction: "Operate all four facilities, invest in equipment and support a diverse fleet.", tier: 5) { evidence in
            [
                evidence.upgradedStations(4),
                evidence.workshopInvestments(45000),
                evidence.bodyVariety(5)
            ]
        }
    }
}
