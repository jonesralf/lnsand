import Foundation
import SwiftUI

enum MatchMood: String, CaseIterable, Identifiable, Codable {
    case casual = "Casual"
    case league = "League"
    case sunset = "Sunset"
    case desert = "Desert"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .casual: "figure.soccer"
        case .league: "trophy.fill"
        case .sunset: "sunset.fill"
        case .desert: "wind"
        }
    }
}

enum SandIntensity: String, CaseIterable, Identifiable, Codable {
    case relaxed = "Relaxed"
    case balanced = "Balanced"
    case competitive = "Competitive"

    var id: String { rawValue }
}

struct SandTeam: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var colorName: String
    var captain: String
    var homeBase: String
    var createdAt: Date
    var roster: [String]
    var style: String
    var story: String
    var achievements: [String]
    var contactNote: String
    var preferredFormat: String

    var initials: String {
        name.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined().uppercased()
    }
}

struct SandPlayer: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var nickname: String
    var preferredFoot: String
    var attack: Int
    var defense: Int
    var stamina: Int

    var rating: Int {
        attack + defense + stamina
    }
}

struct SandLocation: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var city: String
    var vibe: String
    var distanceKm: Double
    var surface: String
    var lights: Bool
    var showers: Bool
    var nextWindow: String
    var popularity: Int

    var amenities: [String] {
        var result = [surface]
        if lights { result.append("Lights") }
        if showers { result.append("Showers") }
        return result
    }
}

struct SandMatch: Identifiable, Codable, Hashable {
    let id: UUID
    var date: Date
    var homeTeamID: UUID
    var awayTeamID: UUID
    var locationID: UUID
    var mood: MatchMood
    var homeScore: Int
    var awayScore: Int
    var mvpPlayerID: UUID
    var notes: String

    var scoreline: String {
        "\(homeScore)-\(awayScore)"
    }
}

struct PlayerStanding: Identifiable, Hashable {
    let player: SandPlayer
    let mvps: Int
    let wins: Int
    let matches: Int

    var id: UUID { player.id }

    var score: Int {
        player.rating + mvps * 12 + wins * 5 + matches * 2
    }
}

struct SandPlaybookItem: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let minutes: Int
    let focus: String
    let instruction: String
    let markers: [String]
}

struct SandEventIdea: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let city: String
    let format: String
    let prize: String
    let note: String
}

struct SandBooking: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var date: Date
    var teamAID: UUID
    var teamBID: UUID
    var locationID: UUID
    var maxPlayers: Int
    var confirmedPlayers: Int
    var kitNote: String
    var status: String

    var fillRatio: Double {
        min(Double(confirmedPlayers) / Double(max(maxPlayers, 1)), 1)
    }
}

struct SandChallenge: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var reward: String
    var sponsor: String
    var progress: Int
    var target: Int
    var isJoined: Bool

    var ratio: Double {
        min(Double(progress) / Double(max(target, 1)), 1)
    }
}

struct SandGearItem: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var owner: String
    var quantity: Int
    var packed: Bool
}

struct SafetyChecklistItem: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var detail: String
    var checked: Bool
}

struct SandActivity: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var detail: String
    var icon: String
    var date: Date
}

final class LTSandFootballStore: ObservableObject {
    @Published var teams: [SandTeam] {
        didSet { save(teams, key: Keys.teams) }
    }

    @Published var players: [SandPlayer] {
        didSet { save(players, key: Keys.players) }
    }

    @Published var locations: [SandLocation] {
        didSet { save(locations, key: Keys.locations) }
    }

    @Published var matches: [SandMatch] {
        didSet { save(matches, key: Keys.matches) }
    }

    @Published var bookings: [SandBooking] {
        didSet { save(bookings, key: Keys.bookings) }
    }

    @Published var challenges: [SandChallenge] {
        didSet { save(challenges, key: Keys.challenges) }
    }

    @Published var gear: [SandGearItem] {
        didSet { save(gear, key: Keys.gear) }
    }

    @Published var safetyItems: [SafetyChecklistItem] {
        didSet { save(safetyItems, key: Keys.safetyItems) }
    }

    @Published var activities: [SandActivity] {
        didSet { save(activities, key: Keys.activities) }
    }

    @Published var preferredCity: String {
        didSet { UserDefaults.standard.set(preferredCity, forKey: Keys.preferredCity) }
    }

    @Published var defaultMinutes: Int {
        didSet { UserDefaults.standard.set(defaultMinutes, forKey: Keys.defaultMinutes) }
    }

    @Published var intensity: SandIntensity {
        didSet { UserDefaults.standard.set(intensity.rawValue, forKey: Keys.intensity) }
    }

    @Published var notificationsEnabled: Bool {
        didSet { UserDefaults.standard.set(notificationsEnabled, forKey: Keys.notificationsEnabled) }
    }

    @Published var autoPickMVP: Bool {
        didSet { UserDefaults.standard.set(autoPickMVP, forKey: Keys.autoPickMVP) }
    }

    @Published var showDesertTips: Bool {
        didSet { UserDefaults.standard.set(showDesertTips, forKey: Keys.showDesertTips) }
    }

    init() {
        teams = Self.load([SandTeam].self, key: Keys.teams) ?? SeedData.teams
        players = Self.load([SandPlayer].self, key: Keys.players) ?? SeedData.players
        locations = Self.load([SandLocation].self, key: Keys.locations) ?? SeedData.locations
        matches = Self.load([SandMatch].self, key: Keys.matches) ?? SeedData.matches
        bookings = Self.load([SandBooking].self, key: Keys.bookings) ?? SeedData.bookings
        challenges = Self.load([SandChallenge].self, key: Keys.challenges) ?? SeedData.challenges
        gear = Self.load([SandGearItem].self, key: Keys.gear) ?? SeedData.gear
        safetyItems = Self.load([SafetyChecklistItem].self, key: Keys.safetyItems) ?? SeedData.safetyItems
        activities = Self.load([SandActivity].self, key: Keys.activities) ?? SeedData.activities
        preferredCity = UserDefaults.standard.string(forKey: Keys.preferredCity) ?? "Alexandria"
        let savedMinutes = UserDefaults.standard.integer(forKey: Keys.defaultMinutes)
        defaultMinutes = savedMinutes == 0 ? 18 : savedMinutes
        intensity = SandIntensity(rawValue: UserDefaults.standard.string(forKey: Keys.intensity) ?? "") ?? .balanced
        notificationsEnabled = UserDefaults.standard.object(forKey: Keys.notificationsEnabled) as? Bool ?? true
        autoPickMVP = UserDefaults.standard.object(forKey: Keys.autoPickMVP) as? Bool ?? true
        showDesertTips = UserDefaults.standard.object(forKey: Keys.showDesertTips) as? Bool ?? true

        let existingTeamIDs = Set(teams.map(\.id))
        let missingSeedTeams = SeedData.teams.filter { !existingTeamIDs.contains($0.id) }
        if !missingSeedTeams.isEmpty {
            teams.append(contentsOf: missingSeedTeams)
        }
    }

    var nearbyLocations: [SandLocation] {
        locations.sorted { lhs, rhs in
            if lhs.distanceKm == rhs.distanceKm {
                return lhs.popularity > rhs.popularity
            }
            return lhs.distanceKm < rhs.distanceKm
        }
    }

    var upcomingMatch: SandMatch? {
        matches.sorted { $0.date > $1.date }.first
    }

    var nextBooking: SandBooking? {
        bookings.sorted { $0.date < $1.date }.first
    }

    var totalGoals: Int {
        matches.map { $0.homeScore + $0.awayScore }.reduce(0, +)
    }

    var averageGoals: Double {
        guard !matches.isEmpty else { return 0 }
        return Double(totalGoals) / Double(matches.count)
    }

    var strongestTeam: SandTeam? {
        teams.max { lhs, rhs in
            rosterScore(for: lhs) < rosterScore(for: rhs)
        }
    }

    var sandReadiness: Int {
        let packed = gear.filter(\.packed).count
        let safety = safetyItems.filter(\.checked).count
        let base = min(100, teams.count * 12 + players.count * 5 + locations.count * 7 + matches.count * 4 + bookings.count * 6 + packed * 4 + safety * 5)
        return showDesertTips ? min(100, base + 6) : base
    }

    var packedGearCount: Int {
        gear.filter(\.packed).count
    }

    var safetyProgress: Double {
        guard !safetyItems.isEmpty else { return 0 }
        return Double(safetyItems.filter(\.checked).count) / Double(safetyItems.count)
    }

    var playerStandings: [PlayerStanding] {
        players.map { player in
            let mvpCount = matches.filter { $0.mvpPlayerID == player.id }.count
            let played = matches.filter { match in
                team(id: match.homeTeamID)?.roster.contains(player.name) == true ||
                team(id: match.awayTeamID)?.roster.contains(player.name) == true
            }
            let wins = played.filter { match in
                guard let home = team(id: match.homeTeamID), let away = team(id: match.awayTeamID) else { return false }
                let playerOnHome = home.roster.contains(player.name)
                let playerOnAway = away.roster.contains(player.name)
                return (playerOnHome && match.homeScore > match.awayScore) || (playerOnAway && match.awayScore > match.homeScore)
            }.count
            return PlayerStanding(player: player, mvps: mvpCount, wins: wins, matches: played.count)
        }
        .sorted { $0.score > $1.score }
    }

    func team(id: UUID) -> SandTeam? {
        teams.first { $0.id == id }
    }

    func player(id: UUID) -> SandPlayer? {
        players.first { $0.id == id }
    }

    func location(id: UUID) -> SandLocation? {
        locations.first { $0.id == id }
    }

    func rosterScore(for team: SandTeam) -> Int {
        team.roster.compactMap { name in
            players.first { $0.name == name }?.rating
        }.reduce(0, +)
    }

    func addQuickMatch() {
        guard teams.count >= 2, let location = nearbyLocations.first, let mvp = players.first else { return }
        let firstTeam = teams[0]
        let secondTeam = teams[1]
        let match = SandMatch(
            id: UUID(),
            date: Date(),
            homeTeamID: firstTeam.id,
            awayTeamID: secondTeam.id,
            locationID: location.id,
            mood: .sunset,
            homeScore: Int.random(in: 2...7),
            awayScore: Int.random(in: 1...6),
            mvpPlayerID: mvp.id,
            notes: "Quick sand session in \(preferredCity)."
        )
        matches.insert(match, at: 0)
        addActivity(title: "Quick match logged", detail: "\(firstTeam.name) vs \(secondTeam.name) at \(location.name)", icon: "figure.soccer")
    }

    func createTeam(name: String, captain: String) {
        let newTeam = SandTeam(
            id: UUID(),
            name: name.isEmpty ? "New Sand Five" : name,
            colorName: ["turquoise", "coral", "lapis", "palm"].randomElement() ?? "turquoise",
            captain: captain.isEmpty ? "Open captain" : captain,
            homeBase: preferredCity,
            createdAt: Date(),
            roster: Array(players.prefix(4).map(\.name)),
            style: "Balanced pickup squad",
            story: "A new local group for quick sand sessions around \(preferredCity).",
            achievements: ["Newly formed", "Open roster", "Ready for friendlies"],
            contactNote: "Invite through the captain chat before match day.",
            preferredFormat: "\(defaultMinutes)-minute sets"
        )
        teams.insert(newTeam, at: 0)
        addActivity(title: "Squad created", detail: "\(newTeam.name) is ready in \(newTeam.homeBase)", icon: "person.3.fill")
    }

    func addLocation(name: String, city: String) {
        let location = SandLocation(
            id: UUID(),
            name: name.isEmpty ? "Unnamed Sand Pitch" : name,
            city: city.isEmpty ? preferredCity : city,
            vibe: "Community pickup",
            distanceKm: Double.random(in: 0.4...8.8).rounded(toPlaces: 1),
            surface: "Soft sand",
            lights: Bool.random(),
            showers: Bool.random(),
            nextWindow: "Tonight 19:00",
            popularity: Int.random(in: 68...96)
        )
        locations.insert(location, at: 0)
        addActivity(title: "Field added", detail: "\(location.name), \(location.city)", icon: "mappin.and.ellipse")
    }

    func createBooking(title: String) {
        guard teams.count >= 2, let location = nearbyLocations.first else { return }
        let booking = SandBooking(
            id: UUID(),
            title: title.isEmpty ? "Sunset Sand Match" : title,
            date: Date(timeIntervalSinceNow: 86_400),
            teamAID: teams[0].id,
            teamBID: teams[1].id,
            locationID: location.id,
            maxPlayers: 10,
            confirmedPlayers: min(players.count, 8),
            kitNote: "Bring light shirts, water and a spare ball.",
            status: "Draft"
        )
        bookings.insert(booking, at: 0)
        addActivity(title: "Match plan drafted", detail: "\(booking.title) at \(location.name)", icon: "calendar.badge.plus")
    }

    func toggleChallenge(_ challenge: SandChallenge) {
        guard let index = challenges.firstIndex(where: { $0.id == challenge.id }) else { return }
        challenges[index].isJoined.toggle()
        if challenges[index].isJoined {
            challenges[index].progress = min(challenges[index].target, challenges[index].progress + 1)
            addActivity(title: "Challenge joined", detail: challenges[index].title, icon: "target")
        }
    }

    func toggleGear(_ item: SandGearItem) {
        guard let index = gear.firstIndex(where: { $0.id == item.id }) else { return }
        gear[index].packed.toggle()
    }

    func toggleSafety(_ item: SafetyChecklistItem) {
        guard let index = safetyItems.firstIndex(where: { $0.id == item.id }) else { return }
        safetyItems[index].checked.toggle()
    }

    func addGear(title: String, owner: String) {
        let item = SandGearItem(id: UUID(), title: title.isEmpty ? "Extra match item" : title, owner: owner.isEmpty ? "Team bag" : owner, quantity: 1, packed: false)
        gear.insert(item, at: 0)
        addActivity(title: "Gear item added", detail: item.title, icon: "duffle.bag.fill")
    }

    private func addActivity(title: String, detail: String, icon: String) {
        activities.insert(SandActivity(id: UUID(), title: title, detail: detail, icon: icon, date: Date()), at: 0)
        activities = Array(activities.prefix(20))
    }

    private func save<T: Encodable>(_ value: T, key: String) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    private static func load<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    private enum Keys {
        static let teams = "ltSandFootball.teams"
        static let players = "ltSandFootball.players"
        static let locations = "ltSandFootball.locations"
        static let matches = "ltSandFootball.matches"
        static let bookings = "ltSandFootball.bookings"
        static let challenges = "ltSandFootball.challenges"
        static let gear = "ltSandFootball.gear"
        static let safetyItems = "ltSandFootball.safetyItems"
        static let activities = "ltSandFootball.activities"
        static let preferredCity = "ltSandFootball.preferredCity"
        static let defaultMinutes = "ltSandFootball.defaultMinutes"
        static let intensity = "ltSandFootball.intensity"
        static let notificationsEnabled = "ltSandFootball.notificationsEnabled"
        static let autoPickMVP = "ltSandFootball.autoPickMVP"
        static let showDesertTips = "ltSandFootball.showDesertTips"
    }
}

private extension Double {
    func rounded(toPlaces places: Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
}

enum SeedData {
    static let players: [SandPlayer] = [
        SandPlayer(id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!, name: "Omar Nabil", nickname: "Dune 9", preferredFoot: "Right", attack: 87, defense: 68, stamina: 82),
        SandPlayer(id: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!, name: "Mina Adel", nickname: "Cairo Wall", preferredFoot: "Left", attack: 72, defense: 88, stamina: 80),
        SandPlayer(id: UUID(uuidString: "33333333-3333-3333-3333-333333333333")!, name: "Youssef Samir", nickname: "Salt Sprint", preferredFoot: "Right", attack: 84, defense: 74, stamina: 91),
        SandPlayer(id: UUID(uuidString: "44444444-4444-4444-4444-444444444444")!, name: "Karim Fouad", nickname: "Giza Touch", preferredFoot: "Both", attack: 79, defense: 77, stamina: 85),
        SandPlayer(id: UUID(uuidString: "55555555-5555-5555-5555-555555555555")!, name: "Hassan Zaki", nickname: "Palm Keeper", preferredFoot: "Right", attack: 63, defense: 92, stamina: 76),
        SandPlayer(id: UUID(uuidString: "66666666-6666-6666-6666-666666666666")!, name: "Tarek Amin", nickname: "Red Sea", preferredFoot: "Left", attack: 90, defense: 61, stamina: 79),
        SandPlayer(id: UUID(uuidString: "12121212-1212-1212-1212-121212121212")!, name: "Mahmoud Saad", nickname: "Canal Runner", preferredFoot: "Right", attack: 77, defense: 83, stamina: 86),
        SandPlayer(id: UUID(uuidString: "13131313-1313-1313-1313-131313131313")!, name: "Nour El Din", nickname: "Matruh Breeze", preferredFoot: "Left", attack: 82, defense: 70, stamina: 88),
        SandPlayer(id: UUID(uuidString: "14141414-1414-1414-1414-141414141414")!, name: "Adel Fathy", nickname: "Port Shield", preferredFoot: "Right", attack: 69, defense: 90, stamina: 78),
        SandPlayer(id: UUID(uuidString: "15151515-1515-1515-1515-151515151515")!, name: "Samir Lofty", nickname: "Luxor Line", preferredFoot: "Both", attack: 81, defense: 73, stamina: 84),
        SandPlayer(id: UUID(uuidString: "16161616-1616-1616-1616-161616161616")!, name: "Bassem Hany", nickname: "Suez Switch", preferredFoot: "Right", attack: 74, defense: 80, stamina: 89),
        SandPlayer(id: UUID(uuidString: "17171717-1717-1717-1717-171717171717")!, name: "Fady Riad", nickname: "Marina Volley", preferredFoot: "Left", attack: 88, defense: 64, stamina: 83)
    ]

    static let teams: [SandTeam] = [
        SandTeam(id: UUID(uuidString: "AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA")!, name: "Alexandria Beach SC", colorName: "turquoise", captain: "Omar Nabil", homeBase: "Alexandria Corniche", createdAt: Date(timeIntervalSinceNow: -86_400 * 42), roster: ["Omar Nabil", "Mina Adel", "Youssef Samir", "Hassan Zaki"], style: "High-tempo wing play", story: "A Corniche-based community squad that prefers sunset matches near Mamoura and Stanley-style beach sessions.", achievements: ["Mamoura Sunset League finalists", "Best attendance streak", "Known for late cutback goals"], contactNote: "Captain confirms availability in the Alexandria beach group by noon.", preferredFormat: "4v4 first to 7"),
        SandTeam(id: UUID(uuidString: "BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB")!, name: "Giza Dune Five", colorName: "coral", captain: "Karim Fouad", homeBase: "Giza Plateau", createdAt: Date(timeIntervalSinceNow: -86_400 * 31), roster: ["Karim Fouad", "Tarek Amin", "Mina Adel", "Youssef Samir"], style: "Compact defense and counters", story: "A desert-training squad built around short ladders, hard pressing and early morning sessions outside the city rush.", achievements: ["Giza Dawn Ladder hosts", "Three clean-set wins", "Strongest draft balance"], contactNote: "Bring shade plan and water share before joining their dawn slots.", preferredFormat: "King of the pitch"),
        SandTeam(id: UUID(uuidString: "CCCCCCCC-CCCC-CCCC-CCCC-CCCCCCCCCCCC")!, name: "Hurghada Red Sea Touch", colorName: "lapis", captain: "Tarek Amin", homeBase: "Hurghada Marina", createdAt: Date(timeIntervalSinceNow: -86_400 * 24), roster: ["Tarek Amin", "Omar Nabil", "Karim Fouad", "Hassan Zaki"], style: "Technical touch and mixed drafts", story: "A tourist-friendly Red Sea group that mixes locals and visitors without stacking one side.", achievements: ["Red Sea Tourist Mix winners", "Top MVP share", "Best hospitality rating"], contactNote: "Open to guest players when squads are drafted before 17:00.", preferredFormat: "Draft teams, 12-minute sets"),
        SandTeam(id: UUID(uuidString: "DADADADA-DADA-DADA-DADA-DADADADADADA")!, name: "Port Said Shoreline", colorName: "palm", captain: "Adel Fathy", homeBase: "Port Said Beach", createdAt: Date(timeIntervalSinceNow: -86_400 * 19), roster: ["Adel Fathy", "Mahmoud Saad", "Bassem Hany", "Nour El Din"], style: "Keeper-led structure", story: "A Canal-side defensive group that treats every session like a compact tournament bracket.", achievements: ["Two clean 8-minute sets", "Best keeper zone discipline", "Canal Cup semifinalists"], contactNote: "Ask Adel for keeper rotation before accepting a challenge.", preferredFormat: "5v5 timed halves"),
        SandTeam(id: UUID(uuidString: "EAEAEAEA-EAEA-EAEA-EAEA-EAEAEAEAEAEA")!, name: "Suez Sand Runners", colorName: "turquoise", captain: "Bassem Hany", homeBase: "Suez Canal Promenade", createdAt: Date(timeIntervalSinceNow: -86_400 * 15), roster: ["Bassem Hany", "Mahmoud Saad", "Samir Lofty", "Fady Riad"], style: "Transition sprints", story: "A stamina-heavy squad using canal wind and open sand for quick transition drills.", achievements: ["Fastest recovery drill", "Six-match attendance run", "Top stamina average"], contactNote: "They prefer compact rosters and strict water breaks.", preferredFormat: "3-team rotation"),
        SandTeam(id: UUID(uuidString: "FAFAFAFA-FAFA-FAFA-FAFA-FAFAFAFAFAFA")!, name: "Marsa Matruh Coast XI", colorName: "lapis", captain: "Nour El Din", homeBase: "Marsa Matruh Shore", createdAt: Date(timeIntervalSinceNow: -86_400 * 11), roster: ["Nour El Din", "Fady Riad", "Omar Nabil", "Adel Fathy"], style: "Wide passing and beach volleys", story: "A summer-coast team that plays patient wide patterns and keeps friendlies social but competitive.", achievements: ["Best new coast squad", "Volley challenge leaders", "Highest fair-play notes"], contactNote: "Guest players welcome when the session is marked Casual.", preferredFormat: "4v4 beach goals")
    ]

    static let locations: [SandLocation] = [
        SandLocation(id: UUID(uuidString: "DDDDDDDD-DDDD-DDDD-DDDD-DDDDDDDDDDDD")!, name: "Mamoura Beach Court", city: "Alexandria", vibe: "Sea breeze pickup", distanceKm: 1.2, surface: "Fine beach sand", lights: true, showers: true, nextWindow: "Today 18:30", popularity: 94),
        SandLocation(id: UUID(uuidString: "EEEEEEEE-EEEE-EEEE-EEEE-EEEEEEEEEEEE")!, name: "Giza Plateau Sand Grid", city: "Giza", vibe: "Desert training", distanceKm: 5.6, surface: "Packed desert sand", lights: false, showers: false, nextWindow: "Tomorrow 07:00", popularity: 82),
        SandLocation(id: UUID(uuidString: "FFFFFFFF-FFFF-FFFF-FFFF-FFFFFFFFFFFF")!, name: "New Cairo Palm Pitch", city: "Cairo", vibe: "After-work league", distanceKm: 7.8, surface: "Soft sand", lights: true, showers: false, nextWindow: "Tonight 20:00", popularity: 88),
        SandLocation(id: UUID(uuidString: "99999999-9999-9999-9999-999999999999")!, name: "Hurghada Marina Sand", city: "Hurghada", vibe: "Tourist friendly", distanceKm: 2.9, surface: "Deep beach sand", lights: true, showers: true, nextWindow: "Friday 17:00", popularity: 91)
    ]

    static let matches: [SandMatch] = [
        SandMatch(id: UUID(), date: Date(timeIntervalSinceNow: -86_400), homeTeamID: teams[0].id, awayTeamID: teams[1].id, locationID: locations[0].id, mood: .sunset, homeScore: 6, awayScore: 4, mvpPlayerID: players[0].id, notes: "Late equalizer streak turned into a clean sand win."),
        SandMatch(id: UUID(), date: Date(timeIntervalSinceNow: -86_400 * 3), homeTeamID: teams[2].id, awayTeamID: teams[0].id, locationID: locations[3].id, mood: .league, homeScore: 5, awayScore: 5, mvpPlayerID: players[2].id, notes: "Balanced match, keeper saves decided the final minutes.")
    ]

    static let bookings: [SandBooking] = [
        SandBooking(id: UUID(uuidString: "10101010-1010-1010-1010-101010101010")!, title: "Mamoura Sunset League", date: Date(timeIntervalSinceNow: 86_400), teamAID: teams[0].id, teamBID: teams[1].id, locationID: locations[0].id, maxPlayers: 10, confirmedPlayers: 8, kitNote: "White and green shirts, two balls, 10 cones, shared water cooler.", status: "Open"),
        SandBooking(id: UUID(uuidString: "20202020-2020-2020-2020-202020202020")!, title: "Giza Dawn Ladder", date: Date(timeIntervalSinceNow: 86_400 * 3), teamAID: teams[1].id, teamBID: teams[2].id, locationID: locations[1].id, maxPlayers: 12, confirmedPlayers: 7, kitNote: "Early shade plan, first-aid pouch and packed-sand boots optional.", status: "Draft")
    ]

    static let challenges: [SandChallenge] = [
        SandChallenge(id: UUID(uuidString: "30303030-3030-3030-3030-303030303030")!, title: "Score from a soft-sand cutback", reward: "MVP +3 bonus", sponsor: "Alex Sand Kings", progress: 2, target: 5, isJoined: true),
        SandChallenge(id: UUID(uuidString: "40404040-4040-4040-4040-404040404040")!, title: "Keep a clean 8-minute defensive set", reward: "Captain pick next match", sponsor: "Giza Dune Five", progress: 1, target: 3, isJoined: false),
        SandChallenge(id: UUID(uuidString: "50505050-5050-5050-5050-505050505050")!, title: "Bring two new players to a beach session", reward: "Host badge", sponsor: "Red Sea Touch", progress: 4, target: 6, isJoined: true)
    ]

    static let gear: [SandGearItem] = [
        SandGearItem(id: UUID(uuidString: "60606060-6060-6060-6060-606060606060")!, title: "Size 5 beach ball", owner: "Omar", quantity: 2, packed: true),
        SandGearItem(id: UUID(uuidString: "70707070-7070-7070-7070-707070707070")!, title: "Flat cones", owner: "Mina", quantity: 10, packed: true),
        SandGearItem(id: UUID(uuidString: "80808080-8080-8080-8080-808080808080")!, title: "Water cooler", owner: "Karim", quantity: 1, packed: false),
        SandGearItem(id: UUID(uuidString: "81818181-8181-8181-8181-818181818181")!, title: "First-aid pouch", owner: "Team bag", quantity: 1, packed: true)
    ]

    static let safetyItems: [SafetyChecklistItem] = [
        SafetyChecklistItem(id: UUID(uuidString: "82828282-8282-8282-8282-828282828282")!, title: "Heat window checked", detail: "Avoid peak sun and prefer early morning or sunset slots.", checked: true),
        SafetyChecklistItem(id: UUID(uuidString: "83838383-8383-8383-8383-838383838383")!, title: "Hydration assigned", detail: "One player owns water breaks every 8 minutes.", checked: false),
        SafetyChecklistItem(id: UUID(uuidString: "84848484-8484-8484-8484-848484848484")!, title: "Surface scan done", detail: "Remove stones, glass and hard debris before kickoff.", checked: true),
        SafetyChecklistItem(id: UUID(uuidString: "85858585-8585-8585-8585-858585858585")!, title: "Keeper zone marked", detail: "Use cones or towels so collisions stay predictable.", checked: false)
    ]

    static let activities: [SandActivity] = [
        SandActivity(id: UUID(uuidString: "86868686-8686-8686-8686-868686868686")!, title: "Mamoura Sunset League opened", detail: "8 of 10 players confirmed for tomorrow.", icon: "calendar", date: Date(timeIntervalSinceNow: -3_600)),
        SandActivity(id: UUID(uuidString: "87878787-8787-8787-8787-878787878787")!, title: "Omar earned MVP", detail: "Dune 9 scored twice from cutbacks.", icon: "medal.fill", date: Date(timeIntervalSinceNow: -86_400)),
        SandActivity(id: UUID(uuidString: "88888888-8888-8888-8888-888888888888")!, title: "New Cairo Palm Pitch saved", detail: "After-work league slot added to radar.", icon: "mappin.and.ellipse", date: Date(timeIntervalSinceNow: -86_400 * 2))
    ]

    static let playbook: [SandPlaybookItem] = [
        SandPlaybookItem(title: "Wind-side pressing", minutes: 12, focus: "Defense", instruction: "Start every recovery facing the wind, then force the carrier toward deeper sand where acceleration drops.", markers: ["3 cones", "2 waves", "keeper cue"]),
        SandPlaybookItem(title: "Two-touch dune rondo", minutes: 9, focus: "Control", instruction: "Four friends rotate around a soft-sand square. The receiver must kill the bounce with the first touch and release before sinking.", markers: ["barefoot", "tight grid", "fast reset"]),
        SandPlaybookItem(title: "Sunset sprint finish", minutes: 15, focus: "Finishing", instruction: "A winger attacks from the hard edge, cuts into soft sand, then shoots before the second defender closes.", markers: ["left lane", "near post", "MVP bonus"])
    ]

    static let eventIdeas: [SandEventIdea] = [
        SandEventIdea(title: "Alexandria Afterglow Cup", city: "Alexandria", format: "4v4, first to 7", prize: "Golden shell MVP", note: "Best for beach groups that want short, high-energy rounds before dinner."),
        SandEventIdea(title: "Giza Dune Ladder", city: "Giza", format: "King of the pitch", prize: "Captain seed", note: "A desert-style ranking night where the winner stays and challengers rotate every 12 minutes."),
        SandEventIdea(title: "Red Sea Tourist Mix", city: "Hurghada", format: "Draft teams", prize: "Marina table", note: "Use balanced drafts so visitors and locals play together without one stacked side.")
    ]
}

extension Color {
    static let sandInk = Color(red: 0.18, green: 0.14, blue: 0.10)
    static let sandPapyrus = Color(red: 0.98, green: 0.94, blue: 0.84)
    static let sandGold = Color(red: 0.88, green: 0.58, blue: 0.20)
    static let sandCoral = Color(red: 0.82, green: 0.27, blue: 0.22)
    static let sandTeal = Color(red: 0.04, green: 0.38, blue: 0.32)
    static let sandLapis = Color(red: 0.08, green: 0.23, blue: 0.48)
    static let sandPalm = Color(red: 0.23, green: 0.46, blue: 0.22)
    static let sandMuted = Color(red: 0.42, green: 0.34, blue: 0.25)
}

extension SandTeam {
    var accentColor: Color {
        switch colorName {
        case "coral": .sandCoral
        case "lapis": .sandLapis
        case "palm": .sandPalm
        default: .sandTeal
        }
    }
}
