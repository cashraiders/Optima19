import Foundation

enum AlloyShowCalendar {
    static let all: [AlloyShow] = [
        foundryHallCoachworkSalon(), foundryHallColorExhibition(), foundryHallWheelAssembly(), foundryHallPerformanceShowcase(),
        foundryHallStanceGathering(), pierPavilionCoachworkSalon(), pierPavilionColorExhibition(), pierPavilionWheelAssembly(),
        pierPavilionPerformanceShowcase(), pierPavilionStanceGathering(), gasometerLawnCoachworkSalon(), gasometerLawnColorExhibition(),
        gasometerLawnWheelAssembly(), gasometerLawnPerformanceShowcase(), gasometerLawnStanceGathering(), glassArcadeCoachworkSalon(),
        glassArcadeColorExhibition(), glassArcadeWheelAssembly(), glassArcadePerformanceShowcase(), glassArcadeStanceGathering(),
        museumCourtCoachworkSalon(), museumCourtColorExhibition(), museumCourtWheelAssembly(), museumCourtPerformanceShowcase(),
        museumCourtStanceGathering(), railShedCoachworkSalon(), railShedColorExhibition(), railShedWheelAssembly(),
        railShedPerformanceShowcase(), railShedStanceGathering(), breweryYardCoachworkSalon(), breweryYardColorExhibition(),
        breweryYardWheelAssembly(), breweryYardPerformanceShowcase(), breweryYardStanceGathering(), observatoryTerraceCoachworkSalon(),
        observatoryTerraceColorExhibition(), observatoryTerraceWheelAssembly(), observatoryTerracePerformanceShowcase(), observatoryTerraceStanceGathering(),
        grandAssemblyCoachworkSalon(), grandAssemblyColorExhibition(), grandAssemblyWheelAssembly(), grandAssemblyPerformanceShowcase(),
        grandAssemblyStanceGathering(),
    ]

    private static func foundryHallCoachworkSalon() -> AlloyShow {
        AlloyShow(id: "foundry-hall-coachwork-salon", name: "Foundry Hall Coachwork Salon",
            detail: "Reclaimed brick and warm shop lights frame the judging lane. Judges favor deliberate bodywork and a cohesive silhouette.", reward: 900, targetStyle: 54,
            category: .body, reputation: 0)
    }

    private static func foundryHallColorExhibition() -> AlloyShow {
        AlloyShow(id: "foundry-hall-color-exhibition", name: "Foundry Hall Color Exhibition",
            detail: "Reclaimed brick and warm shop lights frame the judging lane. The panel inspects finish quality and color in changing light.", reward: 1020, targetStyle: 56,
            category: .paint, reputation: 0)
    }

    private static func foundryHallWheelAssembly() -> AlloyShow {
        AlloyShow(id: "foundry-hall-wheel-assembly", name: "Foundry Hall Wheel Assembly",
            detail: "Reclaimed brick and warm shop lights frame the judging lane. Fitment, wheel design, and the overall stance lead the score.", reward: 1140, targetStyle: 58,
            category: .wheels, reputation: 0)
    }

    private static func foundryHallPerformanceShowcase() -> AlloyShow {
        AlloyShow(id: "foundry-hall-performance-showcase", name: "Foundry Hall Performance Showcase",
            detail: "Reclaimed brick and warm shop lights frame the judging lane. Engine specification adds points to the presentation score.", reward: 1260, targetStyle: 60,
            category: .engine, reputation: 0)
    }

    private static func foundryHallStanceGathering() -> AlloyShow {
        AlloyShow(id: "foundry-hall-stance-gathering", name: "Foundry Hall Stance Gathering",
            detail: "Reclaimed brick and warm shop lights frame the judging lane. Suspension work and a coherent stance carry extra weight.", reward: 1380, targetStyle: 62,
            category: .suspension, reputation: 0)
    }

    private static func pierPavilionCoachworkSalon() -> AlloyShow {
        AlloyShow(id: "pier-pavilion-coachwork-salon", name: "Pier Pavilion Coachwork Salon",
            detail: "Daylight from the marina reaches every exposed panel. Judges favor deliberate bodywork and a cohesive silhouette.", reward: 1110, targetStyle: 59,
            category: .body, reputation: 0)
    }

    private static func pierPavilionColorExhibition() -> AlloyShow {
        AlloyShow(id: "pier-pavilion-color-exhibition", name: "Pier Pavilion Color Exhibition",
            detail: "Daylight from the marina reaches every exposed panel. The panel inspects finish quality and color in changing light.", reward: 1230, targetStyle: 61,
            category: .paint, reputation: 2)
    }

    private static func pierPavilionWheelAssembly() -> AlloyShow {
        AlloyShow(id: "pier-pavilion-wheel-assembly", name: "Pier Pavilion Wheel Assembly",
            detail: "Daylight from the marina reaches every exposed panel. Fitment, wheel design, and the overall stance lead the score.", reward: 1350, targetStyle: 63,
            category: .wheels, reputation: 4)
    }

    private static func pierPavilionPerformanceShowcase() -> AlloyShow {
        AlloyShow(id: "pier-pavilion-performance-showcase", name: "Pier Pavilion Performance Showcase",
            detail: "Daylight from the marina reaches every exposed panel. Engine specification adds points to the presentation score.", reward: 1470, targetStyle: 65,
            category: .engine, reputation: 6)
    }

    private static func pierPavilionStanceGathering() -> AlloyShow {
        AlloyShow(id: "pier-pavilion-stance-gathering", name: "Pier Pavilion Stance Gathering",
            detail: "Daylight from the marina reaches every exposed panel. Suspension work and a coherent stance carry extra weight.", reward: 1590, targetStyle: 67,
            category: .suspension, reputation: 8)
    }

    private static func gasometerLawnCoachworkSalon() -> AlloyShow {
        AlloyShow(id: "gasometer-lawn-coachwork-salon", name: "Gasometer Lawn Coachwork Salon",
            detail: "An open-air display beneath the old iron gas holder. Judges favor deliberate bodywork and a cohesive silhouette.", reward: 1320, targetStyle: 64,
            category: .body, reputation: 9)
    }

    private static func gasometerLawnColorExhibition() -> AlloyShow {
        AlloyShow(id: "gasometer-lawn-color-exhibition", name: "Gasometer Lawn Color Exhibition",
            detail: "An open-air display beneath the old iron gas holder. The panel inspects finish quality and color in changing light.", reward: 1440, targetStyle: 66,
            category: .paint, reputation: 11)
    }

    private static func gasometerLawnWheelAssembly() -> AlloyShow {
        AlloyShow(id: "gasometer-lawn-wheel-assembly", name: "Gasometer Lawn Wheel Assembly",
            detail: "An open-air display beneath the old iron gas holder. Fitment, wheel design, and the overall stance lead the score.", reward: 1560, targetStyle: 68,
            category: .wheels, reputation: 13)
    }

    private static func gasometerLawnPerformanceShowcase() -> AlloyShow {
        AlloyShow(id: "gasometer-lawn-performance-showcase", name: "Gasometer Lawn Performance Showcase",
            detail: "An open-air display beneath the old iron gas holder. Engine specification adds points to the presentation score.", reward: 1680, targetStyle: 70,
            category: .engine, reputation: 15)
    }

    private static func gasometerLawnStanceGathering() -> AlloyShow {
        AlloyShow(id: "gasometer-lawn-stance-gathering", name: "Gasometer Lawn Stance Gathering",
            detail: "An open-air display beneath the old iron gas holder. Suspension work and a coherent stance carry extra weight.", reward: 1800, targetStyle: 72,
            category: .suspension, reputation: 17)
    }

    private static func glassArcadeCoachworkSalon() -> AlloyShow {
        AlloyShow(id: "glass-arcade-coachwork-salon", name: "Glass Arcade Coachwork Salon",
            detail: "A glass roof brings out fine metallic grain and brightwork. Judges favor deliberate bodywork and a cohesive silhouette.", reward: 1530, targetStyle: 69,
            category: .body, reputation: 18)
    }

    private static func glassArcadeColorExhibition() -> AlloyShow {
        AlloyShow(id: "glass-arcade-color-exhibition", name: "Glass Arcade Color Exhibition",
            detail: "A glass roof brings out fine metallic grain and brightwork. The panel inspects finish quality and color in changing light.", reward: 1650, targetStyle: 71,
            category: .paint, reputation: 20)
    }

    private static func glassArcadeWheelAssembly() -> AlloyShow {
        AlloyShow(id: "glass-arcade-wheel-assembly", name: "Glass Arcade Wheel Assembly",
            detail: "A glass roof brings out fine metallic grain and brightwork. Fitment, wheel design, and the overall stance lead the score.", reward: 1770, targetStyle: 73,
            category: .wheels, reputation: 22)
    }

    private static func glassArcadePerformanceShowcase() -> AlloyShow {
        AlloyShow(id: "glass-arcade-performance-showcase", name: "Glass Arcade Performance Showcase",
            detail: "A glass roof brings out fine metallic grain and brightwork. Engine specification adds points to the presentation score.", reward: 1890, targetStyle: 75,
            category: .engine, reputation: 24)
    }

    private static func glassArcadeStanceGathering() -> AlloyShow {
        AlloyShow(id: "glass-arcade-stance-gathering", name: "Glass Arcade Stance Gathering",
            detail: "A glass roof brings out fine metallic grain and brightwork. Suspension work and a coherent stance carry extra weight.", reward: 2010, targetStyle: 77,
            category: .suspension, reputation: 26)
    }

    private static func museumCourtCoachworkSalon() -> AlloyShow {
        AlloyShow(id: "museum-court-coachwork-salon", name: "Museum Court Coachwork Salon",
            detail: "Cars are shown against the stone arcade of the transport museum. Judges favor deliberate bodywork and a cohesive silhouette.", reward: 1740, targetStyle: 74,
            category: .body, reputation: 27)
    }

    private static func museumCourtColorExhibition() -> AlloyShow {
        AlloyShow(id: "museum-court-color-exhibition", name: "Museum Court Color Exhibition",
            detail: "Cars are shown against the stone arcade of the transport museum. The panel inspects finish quality and color in changing light.", reward: 1860, targetStyle: 76,
            category: .paint, reputation: 29)
    }

    private static func museumCourtWheelAssembly() -> AlloyShow {
        AlloyShow(id: "museum-court-wheel-assembly", name: "Museum Court Wheel Assembly",
            detail: "Cars are shown against the stone arcade of the transport museum. Fitment, wheel design, and the overall stance lead the score.", reward: 1980, targetStyle: 78,
            category: .wheels, reputation: 31)
    }

    private static func museumCourtPerformanceShowcase() -> AlloyShow {
        AlloyShow(id: "museum-court-performance-showcase", name: "Museum Court Performance Showcase",
            detail: "Cars are shown against the stone arcade of the transport museum. Engine specification adds points to the presentation score.", reward: 2100, targetStyle: 80,
            category: .engine, reputation: 33)
    }

    private static func museumCourtStanceGathering() -> AlloyShow {
        AlloyShow(id: "museum-court-stance-gathering", name: "Museum Court Stance Gathering",
            detail: "Cars are shown against the stone arcade of the transport museum. Suspension work and a coherent stance carry extra weight.", reward: 2220, targetStyle: 82,
            category: .suspension, reputation: 35)
    }

    private static func railShedCoachworkSalon() -> AlloyShow {
        AlloyShow(id: "rail-shed-coachwork-salon", name: "Rail Shed Coachwork Salon",
            detail: "A restored locomotive shed provides a long, side-lit display lane. Judges favor deliberate bodywork and a cohesive silhouette.", reward: 1950, targetStyle: 79,
            category: .body, reputation: 36)
    }

    private static func railShedColorExhibition() -> AlloyShow {
        AlloyShow(id: "rail-shed-color-exhibition", name: "Rail Shed Color Exhibition",
            detail: "A restored locomotive shed provides a long, side-lit display lane. The panel inspects finish quality and color in changing light.", reward: 2070, targetStyle: 81,
            category: .paint, reputation: 38)
    }

    private static func railShedWheelAssembly() -> AlloyShow {
        AlloyShow(id: "rail-shed-wheel-assembly", name: "Rail Shed Wheel Assembly",
            detail: "A restored locomotive shed provides a long, side-lit display lane. Fitment, wheel design, and the overall stance lead the score.", reward: 2190, targetStyle: 83,
            category: .wheels, reputation: 40)
    }

    private static func railShedPerformanceShowcase() -> AlloyShow {
        AlloyShow(id: "rail-shed-performance-showcase", name: "Rail Shed Performance Showcase",
            detail: "A restored locomotive shed provides a long, side-lit display lane. Engine specification adds points to the presentation score.", reward: 2310, targetStyle: 85,
            category: .engine, reputation: 42)
    }

    private static func railShedStanceGathering() -> AlloyShow {
        AlloyShow(id: "rail-shed-stance-gathering", name: "Rail Shed Stance Gathering",
            detail: "A restored locomotive shed provides a long, side-lit display lane. Suspension work and a coherent stance carry extra weight.", reward: 2430, targetStyle: 87,
            category: .suspension, reputation: 44)
    }

    private static func breweryYardCoachworkSalon() -> AlloyShow {
        AlloyShow(id: "brewery-yard-coachwork-salon", name: "Brewery Yard Coachwork Salon",
            detail: "An outdoor paddock brings together builders from the city clubs. Judges favor deliberate bodywork and a cohesive silhouette.", reward: 2160, targetStyle: 84,
            category: .body, reputation: 45)
    }

    private static func breweryYardColorExhibition() -> AlloyShow {
        AlloyShow(id: "brewery-yard-color-exhibition", name: "Brewery Yard Color Exhibition",
            detail: "An outdoor paddock brings together builders from the city clubs. The panel inspects finish quality and color in changing light.", reward: 2280, targetStyle: 86,
            category: .paint, reputation: 47)
    }

    private static func breweryYardWheelAssembly() -> AlloyShow {
        AlloyShow(id: "brewery-yard-wheel-assembly", name: "Brewery Yard Wheel Assembly",
            detail: "An outdoor paddock brings together builders from the city clubs. Fitment, wheel design, and the overall stance lead the score.", reward: 2400, targetStyle: 88,
            category: .wheels, reputation: 49)
    }

    private static func breweryYardPerformanceShowcase() -> AlloyShow {
        AlloyShow(id: "brewery-yard-performance-showcase", name: "Brewery Yard Performance Showcase",
            detail: "An outdoor paddock brings together builders from the city clubs. Engine specification adds points to the presentation score.", reward: 2520, targetStyle: 90,
            category: .engine, reputation: 51)
    }

    private static func breweryYardStanceGathering() -> AlloyShow {
        AlloyShow(id: "brewery-yard-stance-gathering", name: "Brewery Yard Stance Gathering",
            detail: "An outdoor paddock brings together builders from the city clubs. Suspension work and a coherent stance carry extra weight.", reward: 2640, targetStyle: 92,
            category: .suspension, reputation: 53)
    }

    private static func observatoryTerraceCoachworkSalon() -> AlloyShow {
        AlloyShow(id: "observatory-terrace-coachwork-salon", name: "Observatory Terrace Coachwork Salon",
            detail: "The evening showcase takes place above the city skyline. Judges favor deliberate bodywork and a cohesive silhouette.", reward: 2370, targetStyle: 89,
            category: .body, reputation: 54)
    }

    private static func observatoryTerraceColorExhibition() -> AlloyShow {
        AlloyShow(id: "observatory-terrace-color-exhibition", name: "Observatory Terrace Color Exhibition",
            detail: "The evening showcase takes place above the city skyline. The panel inspects finish quality and color in changing light.", reward: 2490, targetStyle: 91,
            category: .paint, reputation: 56)
    }

    private static func observatoryTerraceWheelAssembly() -> AlloyShow {
        AlloyShow(id: "observatory-terrace-wheel-assembly", name: "Observatory Terrace Wheel Assembly",
            detail: "The evening showcase takes place above the city skyline. Fitment, wheel design, and the overall stance lead the score.", reward: 2610, targetStyle: 93,
            category: .wheels, reputation: 58)
    }

    private static func observatoryTerracePerformanceShowcase() -> AlloyShow {
        AlloyShow(id: "observatory-terrace-performance-showcase", name: "Observatory Terrace Performance Showcase",
            detail: "The evening showcase takes place above the city skyline. Engine specification adds points to the presentation score.", reward: 2730, targetStyle: 95,
            category: .engine, reputation: 60)
    }

    private static func observatoryTerraceStanceGathering() -> AlloyShow {
        AlloyShow(id: "observatory-terrace-stance-gathering", name: "Observatory Terrace Stance Gathering",
            detail: "The evening showcase takes place above the city skyline. Suspension work and a coherent stance carry extra weight.", reward: 2850, targetStyle: 97,
            category: .suspension, reputation: 62)
    }

    private static func grandAssemblyCoachworkSalon() -> AlloyShow {
        AlloyShow(id: "grand-assembly-coachwork-salon", name: "Grand Assembly Coachwork Salon",
            detail: "The season closes on the polished floor of the civic exhibition hall. Judges favor deliberate bodywork and a cohesive silhouette.", reward: 2580, targetStyle: 94,
            category: .body, reputation: 63)
    }

    private static func grandAssemblyColorExhibition() -> AlloyShow {
        AlloyShow(id: "grand-assembly-color-exhibition", name: "Grand Assembly Color Exhibition",
            detail: "The season closes on the polished floor of the civic exhibition hall. The panel inspects finish quality and color in changing light.", reward: 2700, targetStyle: 96,
            category: .paint, reputation: 65)
    }

    private static func grandAssemblyWheelAssembly() -> AlloyShow {
        AlloyShow(id: "grand-assembly-wheel-assembly", name: "Grand Assembly Wheel Assembly",
            detail: "The season closes on the polished floor of the civic exhibition hall. Fitment, wheel design, and the overall stance lead the score.", reward: 2820, targetStyle: 98,
            category: .wheels, reputation: 67)
    }

    private static func grandAssemblyPerformanceShowcase() -> AlloyShow {
        AlloyShow(id: "grand-assembly-performance-showcase", name: "Grand Assembly Performance Showcase",
            detail: "The season closes on the polished floor of the civic exhibition hall. Engine specification adds points to the presentation score.", reward: 2940, targetStyle: 100,
            category: .engine, reputation: 69)
    }

    private static func grandAssemblyStanceGathering() -> AlloyShow {
        AlloyShow(id: "grand-assembly-stance-gathering", name: "Grand Assembly Stance Gathering",
            detail: "The season closes on the polished floor of the civic exhibition hall. Suspension work and a coherent stance carry extra weight.", reward: 3060, targetStyle: 102,
            category: .suspension, reputation: 71)
    }

}
