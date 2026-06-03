import SwiftUI

struct LTSandFootballContentView: View {
    @StateObject private var store = LTSandFootballStore()

    var body: some View {
        TabView {
            SandCampView()
                .tabItem { Label("Camp", systemImage: "flag.checkered") }
            PlannerView()
                .tabItem { Label("Plan", systemImage: "calendar.badge.plus") }
            MatchFinderView()
                .tabItem { Label("Find", systemImage: "dot.radiowaves.left.and.right") }
            SquadRoomView()
                .tabItem { Label("Squads", systemImage: "person.2.wave.2.fill") }
            MoreHubView()
                .tabItem { Label("More", systemImage: "ellipsis") }
        }
        .environmentObject(store)
        .tint(.sandCoral)
        .preferredColorScheme(.light)
        .dynamicTypeSize(.medium ... .large)
    }
}

private struct SandCampView: View {
    @EnvironmentObject private var store: LTSandFootballStore
    @State private var activePanel: CampPanel?
    @State private var quickMatchMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    CampHero()
                    MatchTicket(activePanel: $activePanel, quickMatchMessage: $quickMatchMessage)
                    ProductCommandCenter(activePanel: $activePanel)
                    ReadinessStrip()
                    ChallengeRail()
                    PlaybookRail()
                    EventIdeas(activePanel: $activePanel)
                    ActivityFeed(activePanel: $activePanel)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 18)
            }
            .desertStage()
            .navigationTitle("Sand Camp")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $activePanel) { panel in
                CampQuickPanel(panel: panel)
                    .environmentObject(store)
                    .presentationDetents([.medium, .large])
            }
            .alert("Match logged", isPresented: Binding(
                get: { quickMatchMessage != nil },
                set: { if !$0 { quickMatchMessage = nil } }
            )) {
                Button("OK", role: .cancel) { quickMatchMessage = nil }
            } message: {
                Text(quickMatchMessage ?? "")
            }
        }
    }
}

private enum CampPanel: String, Identifiable {
    case plans
    case gear
    case safety
    case fields
    case formats
    case activity

    var id: String { rawValue }

    var title: String {
        switch self {
        case .plans: "Match Plans"
        case .gear: "Team Kit"
        case .safety: "Safety"
        case .fields: "Nearby Fields"
        case .formats: "Local Formats"
        case .activity: "Club Activity"
        }
    }
}

private struct CampHero: View {
    @EnvironmentObject private var store: LTSandFootballStore

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("LN Sand Football")
                        .font(.system(size: 42, weight: .black))
                        .lineLimit(2)
                        .minimumScaleFactor(0.72)
                    Text("Egyptian beach and desert match hub")
                        .font(.headline)
                        .foregroundStyle(.white.opacity(0.78))
                }
                Spacer()
                Image("SandBrandMark")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 76, height: 76)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }

            HStack(spacing: 8) {
                HeroChip(text: store.preferredCity, icon: "mappin.circle.fill")
                HeroChip(text: "\(store.defaultMinutes)m sets", icon: "timer")
                HeroChip(text: store.intensity.rawValue, icon: "bolt.fill")
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack(alignment: .bottomTrailing) {
                LinearGradient(colors: [.sandInk, .sandTeal, .sandLapis], startPoint: .topLeading, endPoint: .bottomTrailing)
                SunCourtLines()
                    .stroke(Color.white.opacity(0.22), lineWidth: 2)
                    .frame(width: 190, height: 150)
                    .offset(x: 18, y: 18)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

private struct CampQuickPanel: View {
    @EnvironmentObject private var store: LTSandFootballStore
    let panel: CampPanel
    @State private var bookingTitle = ""
    @State private var gearTitle = ""
    @State private var gearOwner = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    switch panel {
                    case .plans:
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Create a playable match plan from the closest available field.")
                                .font(.callout)
                                .foregroundStyle(Color.sandMuted)
                            TextField("Plan title", text: $bookingTitle)
                                .textFieldStyle(.roundedBorder)
                            Button {
                                store.createBooking(title: bookingTitle)
                                bookingTitle = ""
                            } label: {
                                Label("Draft new plan", systemImage: "calendar.badge.plus")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.sandCoral)
                        }
                        .paperPanel()
                        ForEach(store.bookings) { booking in
                            BookingCard(booking: booking)
                        }

                    case .gear:
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Add and pack match-day kit before players arrive.")
                                .font(.callout)
                                .foregroundStyle(Color.sandMuted)
                            HStack {
                                TextField("Item", text: $gearTitle)
                                    .textFieldStyle(.roundedBorder)
                                TextField("Owner", text: $gearOwner)
                                    .textFieldStyle(.roundedBorder)
                            }
                            Button {
                                store.addGear(title: gearTitle, owner: gearOwner)
                                gearTitle = ""
                                gearOwner = ""
                            } label: {
                                Label("Add kit item", systemImage: "plus")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.sandTeal)
                            GearList()
                        }
                        .paperPanel()

                    case .safety:
                        SafetyPanel()

                    case .fields:
                        RadarPanel()
                        ForEach(store.nearbyLocations) { location in
                            FieldPass(location: location)
                        }

                    case .formats:
                        ForEach(SeedData.eventIdeas) { event in
                            VStack(alignment: .leading, spacing: 8) {
                                Text(event.title)
                                    .font(.title3.weight(.black))
                                Text("\(event.city) • \(event.format)")
                                    .font(.caption.weight(.black))
                                    .foregroundStyle(Color.sandCoral)
                                Text(event.note)
                                    .font(.callout)
                                    .foregroundStyle(Color.sandMuted)
                                Button {
                                    store.createBooking(title: event.title)
                                } label: {
                                    Label("Use this format", systemImage: "calendar.badge.plus")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.bordered)
                            }
                            .paperPanel()
                        }

                    case .activity:
                        ForEach(store.activities) { activity in
                            HStack(alignment: .top, spacing: 12) {
                                Image(systemName: activity.icon)
                                    .foregroundStyle(.white)
                                    .frame(width: 38, height: 38)
                                    .background(Color.sandTeal)
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(activity.title)
                                        .font(.headline)
                                    Text(activity.detail)
                                        .font(.caption)
                                        .foregroundStyle(Color.sandMuted)
                                }
                                Spacer()
                            }
                            .paperPanel()
                        }
                    }
                }
                .padding(16)
            }
            .desertStage()
            .navigationTitle(panel.title)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct HeroChip: View {
    let text: String
    let icon: String

    var body: some View {
        Label(text, systemImage: icon)
            .font(.caption.weight(.bold))
            .lineLimit(1)
            .minimumScaleFactor(0.78)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .foregroundStyle(.white)
            .background(Color.white.opacity(0.14))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

private struct ProductCommandCenter: View {
    @EnvironmentObject private var store: LTSandFootballStore
    @Binding var activePanel: CampPanel?

    var body: some View {
        HStack(spacing: 10) {
            CommandTile(title: "Open plans", value: "\(store.bookings.count)", icon: "calendar", color: .sandLapis) {
                activePanel = .plans
            }
            CommandTile(title: "Gear packed", value: "\(store.packedGearCount)/\(store.gear.count)", icon: "duffle.bag.fill", color: .sandTeal) {
                activePanel = .gear
            }
            CommandTile(title: "Safety", value: "\(Int((store.safetyProgress * 100).rounded()))%", icon: "cross.case.fill", color: .sandCoral) {
                activePanel = .safety
            }
        }
    }
}

private struct CommandTile: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: icon)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                    .background(color)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                Text(value)
                    .font(.title3.weight(.black))
                Text(title)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Color.sandMuted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity, alignment: .leading)
        .paperPanel()
    }
}

private struct MatchTicket: View {
    @EnvironmentObject private var store: LTSandFootballStore
    @Binding var activePanel: CampPanel?
    @Binding var quickMatchMessage: String?

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("NEXT SAND SESSION")
                    .font(.caption.weight(.black))
                    .foregroundStyle(Color.sandMuted)
                Spacer()
                Button {
                    activePanel = .fields
                } label: {
                    Label("Find Match Nearby", systemImage: "location.magnifyingglass")
                        .font(.caption.weight(.black))
                }
                .buttonStyle(.plain)
                .foregroundStyle(Color.sandCoral)
            }
            .padding(.bottom, 14)

            Divider()
                .overlay(Color.sandGold.opacity(0.35))

            HStack(alignment: .center, spacing: 12) {
                TicketTeam(team: store.teams.first)
                VStack(spacing: 8) {
                    Text("VS")
                        .font(.caption.weight(.black))
                        .foregroundStyle(Color.sandMuted)
                    Text(store.nearbyLocations.first?.nextWindow ?? "Tonight")
                        .font(.footnote.weight(.bold))
                        .multilineTextAlignment(.center)
                    Button {
                        let before = store.matches.count
                        store.addQuickMatch()
                        if store.matches.count > before {
                            quickMatchMessage = "A new quick sand session was saved to the match log."
                        } else {
                            quickMatchMessage = "Add at least two squads, one field and one player to log a match."
                        }
                    } label: {
                        Image(systemName: "play.fill")
                            .font(.headline)
                            .frame(width: 44, height: 36)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.sandCoral)
                }
                TicketTeam(team: store.teams.dropFirst().first)
            }
            .padding(.top, 16)

            if let location = store.nearbyLocations.first {
                Text("\(location.name), \(location.city) • \(String(format: "%.1f", location.distanceKm)) km • \(location.vibe)")
                    .font(.callout.weight(.medium))
                    .foregroundStyle(Color.sandInk.opacity(0.74))
                    .multilineTextAlignment(.center)
                    .padding(.top, 16)
            }
        }
        .paperPanel()
    }
}

private struct TicketTeam: View {
    let team: SandTeam?

    var body: some View {
        VStack(spacing: 8) {
            Text(team?.initials ?? "LT")
                .font(.title2.weight(.black))
                .foregroundStyle(.white)
                .frame(width: 64, height: 64)
                .background(team?.accentColor ?? Color.sandGold)
                .clipShape(Circle())
            Text(team?.name ?? "Open Team")
                .font(.subheadline.weight(.black))
                .lineLimit(2)
                .multilineTextAlignment(.center)
            Text(team?.captain ?? "Captain open")
                .font(.caption)
                .foregroundStyle(Color.sandMuted)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct ReadinessStrip: View {
    @EnvironmentObject private var store: LTSandFootballStore

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Camp readiness")
                    .font(.headline)
                Spacer()
                Text("\(store.sandReadiness)%")
                    .font(.title3.weight(.black))
                    .foregroundStyle(Color.sandTeal)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.sandGold.opacity(0.18))
                    Capsule()
                        .fill(LinearGradient(colors: [.sandCoral, .sandGold, .sandTeal], startPoint: .leading, endPoint: .trailing))
                        .frame(width: proxy.size.width * CGFloat(store.sandReadiness) / 100)
                }
            }
            .frame(height: 12)
            HStack {
                ReadinessNote(value: "\(store.players.count)", title: "friends")
                ReadinessNote(value: "\(store.teams.count)", title: "squads")
                ReadinessNote(value: "\(store.locations.count)", title: "fields")
                ReadinessNote(value: "\(store.matches.count)", title: "logs")
            }
        }
        .paperPanel()
    }
}

private struct ReadinessNote: View {
    let value: String
    let title: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.headline.weight(.black))
            Text(title)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(Color.sandMuted)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct ChallengeRail: View {
    @EnvironmentObject private var store: LTSandFootballStore

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Live challenges")
                    .font(.title3.weight(.black))
                Spacer()
                Text("\(store.challenges.filter(\.isJoined).count) joined")
                    .font(.caption.weight(.black))
                    .foregroundStyle(Color.sandCoral)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(store.challenges) { challenge in
                        ChallengeTile(challenge: challenge)
                    }
                }
            }
        }
    }
}

private struct ChallengeTile: View {
    @EnvironmentObject private var store: LTSandFootballStore
    let challenge: SandChallenge

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(challenge.sponsor)
                    .font(.caption.weight(.black))
                    .foregroundStyle(Color.sandTeal)
                Spacer()
                Button {
                    store.toggleChallenge(challenge)
                } label: {
                    Image(systemName: challenge.isJoined ? "checkmark.circle.fill" : "plus.circle")
                        .font(.title3)
                }
                .buttonStyle(.plain)
                .foregroundStyle(challenge.isJoined ? Color.sandTeal : Color.sandCoral)
            }
            Text(challenge.title)
                .font(.headline.weight(.black))
                .fixedSize(horizontal: false, vertical: true)
            Text(challenge.reward)
                .font(.caption.weight(.bold))
                .foregroundStyle(Color.sandCoral)
            ProgressView(value: challenge.ratio)
                .tint(.sandGold)
            Text("\(challenge.progress)/\(challenge.target) complete")
                .font(.caption2.weight(.bold))
                .foregroundStyle(Color.sandMuted)
        }
        .frame(width: 250, alignment: .leading)
        .paperPanel()
    }
}

private struct PlaybookRail: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Sand playbook")
                .font(.title3.weight(.black))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(SeedData.playbook) { item in
                        PlaybookTile(item: item)
                    }
                }
            }
        }
    }
}

private struct PlaybookTile: View {
    let item: SandPlaybookItem

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("\(item.minutes)m")
                    .font(.caption.weight(.black))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                    .background(Color.sandGold)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                Spacer()
                Text(item.focus)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.sandTeal)
            }
            Text(item.title)
                .font(.headline.weight(.black))
            Text(item.instruction)
                .font(.caption)
                .foregroundStyle(Color.sandInk.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
            FlowLine(items: item.markers)
        }
        .frame(width: 246, alignment: .leading)
        .paperPanel()
    }
}

private struct EventIdeas: View {
    @Binding var activePanel: CampPanel?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Local formats")
                    .font(.title3.weight(.black))
                Spacer()
                Button {
                    activePanel = .formats
                } label: {
                    Label("Open", systemImage: "arrow.up.right")
                        .font(.caption.weight(.black))
                }
                .buttonStyle(.plain)
                .foregroundStyle(Color.sandCoral)
            }
            ForEach(SeedData.eventIdeas) { event in
                Button {
                    activePanel = .formats
                } label: {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "sparkles")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(width: 38, height: 38)
                            .background(Color.sandLapis)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(event.title)
                                .font(.headline)
                                .foregroundStyle(Color.sandInk)
                            Text("\(event.city) • \(event.format) • \(event.prize)")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.sandCoral)
                            Text(event.note)
                                .font(.caption)
                                .foregroundStyle(Color.sandMuted)
                        }
                    }
                    .padding(14)
                    .background(Color.white.opacity(0.72))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct ActivityFeed: View {
    @EnvironmentObject private var store: LTSandFootballStore
    @Binding var activePanel: CampPanel?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Club activity")
                    .font(.title3.weight(.black))
                Spacer()
                Button {
                    activePanel = .activity
                } label: {
                    Label("More", systemImage: "list.bullet")
                        .font(.caption.weight(.black))
                }
                .buttonStyle(.plain)
                .foregroundStyle(Color.sandCoral)
            }
            ForEach(store.activities.prefix(4)) { activity in
                Button {
                    activePanel = .activity
                } label: {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: activity.icon)
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(width: 38, height: 38)
                            .background(Color.sandTeal)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        VStack(alignment: .leading, spacing: 3) {
                            Text(activity.title)
                                .font(.subheadline.weight(.black))
                                .foregroundStyle(Color.sandInk)
                            Text(activity.detail)
                                .font(.caption)
                                .foregroundStyle(Color.sandMuted)
                        }
                        Spacer()
                    }
                    .padding(12)
                    .background(Color.white.opacity(0.72))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct PlannerView: View {
    @EnvironmentObject private var store: LTSandFootballStore
    @State private var bookingTitle = ""
    @State private var gearTitle = ""
    @State private var gearOwner = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    PlannerHeader()
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Create match plan")
                            .font(.headline)
                        TextField("Plan title", text: $bookingTitle)
                            .textFieldStyle(.roundedBorder)
                        Button {
                            store.createBooking(title: bookingTitle)
                            bookingTitle = ""
                        } label: {
                            Label("Draft plan from nearest field", systemImage: "calendar.badge.plus")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.sandCoral)
                    }
                    .paperPanel()

                    ForEach(store.bookings) { booking in
                        BookingCard(booking: booking)
                    }

                    SafetyPanel()

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Team kit")
                            .font(.title3.weight(.black))
                        HStack {
                            TextField("Item", text: $gearTitle)
                                .textFieldStyle(.roundedBorder)
                            TextField("Owner", text: $gearOwner)
                                .textFieldStyle(.roundedBorder)
                        }
                        Button {
                            store.addGear(title: gearTitle, owner: gearOwner)
                            gearTitle = ""
                            gearOwner = ""
                        } label: {
                            Label("Add kit item", systemImage: "plus")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        GearList()
                    }
                    .paperPanel()
                }
                .padding(16)
            }
            .desertStage()
            .navigationTitle("Planner")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct PlannerHeader: View {
    @EnvironmentObject private var store: LTSandFootballStore

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Match operations")
                .font(.system(size: 34, weight: .black))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text("Turn a sand field into a playable match: squads, confirmed players, kit, safety and MVP targets in one place.")
                .font(.callout)
                .foregroundStyle(Color.sandMuted)
            if let booking = store.nextBooking, let location = store.location(id: booking.locationID) {
                HStack {
                    Label(booking.status, systemImage: "circle.fill")
                    Spacer()
                    Text(location.name)
                }
                .font(.caption.weight(.black))
                .foregroundStyle(Color.sandCoral)
            }
        }
        .paperPanel()
    }
}

private struct BookingCard: View {
    @EnvironmentObject private var store: LTSandFootballStore
    let booking: SandBooking

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(booking.title)
                        .font(.title3.weight(.black))
                    Text("\(store.team(id: booking.teamAID)?.name ?? "Team A") vs \(store.team(id: booking.teamBID)?.name ?? "Team B")")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.sandMuted)
                }
                Spacer()
                Text(booking.status)
                    .font(.caption.weight(.black))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.sandPapyrus)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            if let location = store.location(id: booking.locationID) {
                Label("\(location.name), \(location.city)", systemImage: "mappin.and.ellipse")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.sandTeal)
            }
            ProgressView(value: booking.fillRatio)
                .tint(.sandCoral)
            HStack {
                Text("\(booking.confirmedPlayers)/\(booking.maxPlayers) confirmed")
                    .font(.caption.weight(.black))
                Spacer()
                Text(booking.kitNote)
                    .font(.caption)
                    .foregroundStyle(Color.sandMuted)
                    .lineLimit(2)
                    .multilineTextAlignment(.trailing)
            }
        }
        .paperPanel()
    }
}

private struct SafetyPanel: View {
    @EnvironmentObject private var store: LTSandFootballStore

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Safety checklist")
                    .font(.title3.weight(.black))
                Spacer()
                Text("\(Int((store.safetyProgress * 100).rounded()))%")
                    .font(.headline.weight(.black))
                    .foregroundStyle(Color.sandTeal)
            }
            ForEach(store.safetyItems) { item in
                Button {
                    store.toggleSafety(item)
                } label: {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: item.checked ? "checkmark.square.fill" : "square")
                            .font(.title3)
                            .foregroundStyle(item.checked ? Color.sandTeal : Color.sandMuted)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.title)
                                .font(.subheadline.weight(.black))
                                .foregroundStyle(Color.sandInk)
                            Text(item.detail)
                                .font(.caption)
                                .foregroundStyle(Color.sandMuted)
                        }
                        Spacer()
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .paperPanel()
    }
}

private struct GearList: View {
    @EnvironmentObject private var store: LTSandFootballStore

    var body: some View {
        VStack(spacing: 8) {
            ForEach(store.gear) { item in
                Button {
                    store.toggleGear(item)
                } label: {
                    HStack {
                        Image(systemName: item.packed ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(item.packed ? Color.sandTeal : Color.sandMuted)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.title)
                                .font(.subheadline.weight(.bold))
                            Text("\(item.quantity)x • \(item.owner)")
                                .font(.caption)
                                .foregroundStyle(Color.sandMuted)
                        }
                        Spacer()
                    }
                    .foregroundStyle(Color.sandInk)
                }
                .buttonStyle(.plain)
                .padding(.vertical, 4)
            }
        }
    }
}

private struct MatchFinderView: View {
    @EnvironmentObject private var store: LTSandFootballStore
    @State private var locationName = ""
    @State private var city = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    RadarPanel()
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Add a playable sand spot")
                            .font(.headline)
                        TextField("Field name", text: $locationName)
                            .textFieldStyle(.roundedBorder)
                        TextField("City", text: $city)
                            .textFieldStyle(.roundedBorder)
                        Button {
                            store.addLocation(name: locationName, city: city)
                            locationName = ""
                            city = ""
                        } label: {
                            Label("Save field", systemImage: "mappin.and.ellipse")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.sandTeal)
                    }
                    .paperPanel()

                    ForEach(store.nearbyLocations) { location in
                        FieldPass(location: location)
                    }
                }
                .padding(16)
            }
            .desertStage()
            .navigationTitle("Find Match Nearby")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct RadarPanel: View {
    @EnvironmentObject private var store: LTSandFootballStore

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Nearby radar")
                        .font(.title2.weight(.black))
                    Text("Sorted by distance, popularity and practical match window.")
                        .font(.callout)
                        .foregroundStyle(Color.sandMuted)
                }
                Spacer()
                ZStack {
                    Circle().stroke(Color.sandTeal.opacity(0.18), lineWidth: 10)
                    Circle().stroke(Color.sandCoral, lineWidth: 4).frame(width: 54, height: 54)
                    Image(systemName: "soccerball")
                        .font(.title2)
                        .foregroundStyle(Color.sandTeal)
                }
                .frame(width: 90, height: 90)
            }
            if let best = store.nearbyLocations.first {
                Text("Best option: \(best.name), \(best.city). \(best.nextWindow), \(best.amenities.joined(separator: " • ")).")
                    .font(.headline)
                    .foregroundStyle(Color.sandInk)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .paperPanel()
    }
}

private struct FieldPass: View {
    let location: SandLocation

    var body: some View {
        HStack(spacing: 0) {
            VStack(spacing: 8) {
                Text(String(format: "%.1f", location.distanceKm))
                    .font(.title2.weight(.black))
                Text("KM")
                    .font(.caption2.weight(.black))
            }
            .frame(width: 76, height: 128)
            .background(Color.sandTeal)
            .foregroundStyle(.white)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(location.name)
                        .font(.headline.weight(.black))
                    Spacer()
                    Text("\(location.popularity)%")
                        .font(.caption.weight(.black))
                        .foregroundStyle(Color.sandCoral)
                }
                Text("\(location.city) • \(location.vibe)")
                    .font(.subheadline)
                    .foregroundStyle(Color.sandMuted)
                FlowLine(items: location.amenities + [location.nextWindow])
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 128, alignment: .leading)
            .background(Color.white.opacity(0.9))
        }
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.sandGold.opacity(0.22), lineWidth: 1))
    }
}

private struct SquadRoomView: View {
    @EnvironmentObject private var store: LTSandFootballStore
    @State private var teamName = ""
    @State private var captain = ""
    @State private var selectedTeam: SandTeam?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    DraftBoard()
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Create a sand squad")
                            .font(.headline)
                        TextField("Squad name", text: $teamName)
                            .textFieldStyle(.roundedBorder)
                        TextField("Captain", text: $captain)
                            .textFieldStyle(.roundedBorder)
                        Button {
                            store.createTeam(name: teamName, captain: captain)
                            teamName = ""
                            captain = ""
                        } label: {
                            Label("Create squad", systemImage: "plus")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.sandCoral)
                    }
                    .paperPanel()

                    ForEach(store.teams) { team in
                        Button {
                            selectedTeam = team
                        } label: {
                            SquadBanner(team: team, score: store.rosterScore(for: team))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .desertStage()
            .navigationTitle("Squad Room")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $selectedTeam) { team in
                TeamDetailView(team: team)
                    .environmentObject(store)
                    .presentationDetents([.large])
            }
        }
    }
}

private struct DraftBoard: View {
    @EnvironmentObject private var store: LTSandFootballStore

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Draft balance")
                .font(.title2.weight(.black))
            Text("Strongest roster now: \(store.strongestTeam?.name ?? "Open draft"). Use this as a warning before friendly matches get too one-sided.")
                .font(.callout)
                .foregroundStyle(Color.sandMuted)
            HStack {
                ForEach(store.teams.prefix(3)) { team in
                    VStack(spacing: 6) {
                        Text(team.initials)
                            .font(.headline.weight(.black))
                            .foregroundStyle(.white)
                            .frame(width: 48, height: 48)
                            .background(team.accentColor)
                            .clipShape(Circle())
                        Text("\(store.rosterScore(for: team))")
                            .font(.caption.weight(.black))
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .paperPanel()
    }
}

private struct SquadBanner: View {
    let team: SandTeam
    let score: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Text(team.initials)
                    .font(.title.weight(.black))
                    .foregroundStyle(.white)
                    .frame(width: 70, height: 70)
                    .background(team.accentColor)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    Text(team.name)
                        .font(.title3.weight(.black))
                    Text("Captain \(team.captain) • \(team.homeBase)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.sandMuted)
                    Text("\(team.style) • roster power \(score)")
                        .font(.caption.weight(.black))
                        .foregroundStyle(Color.sandCoral)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.headline.weight(.black))
                    .foregroundStyle(Color.sandMuted)
            }
            FlowLine(items: team.roster)
        }
        .paperPanel()
    }
}

private struct TeamDetailView: View {
    @EnvironmentObject private var store: LTSandFootballStore
    let team: SandTeam

    private var teamMatches: [SandMatch] {
        store.matches.filter { $0.homeTeamID == team.id || $0.awayTeamID == team.id }
    }

    private var rosterPlayers: [SandPlayer] {
        team.roster.compactMap { name in
            store.players.first { $0.name == name }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(alignment: .top, spacing: 14) {
                            Text(team.initials)
                                .font(.system(size: 34, weight: .black))
                                .foregroundStyle(.white)
                                .frame(width: 86, height: 86)
                                .background(team.accentColor)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            VStack(alignment: .leading, spacing: 5) {
                                Text(team.name)
                                    .font(.system(size: 32, weight: .black))
                                    .lineLimit(2)
                                    .minimumScaleFactor(0.75)
                                Text(team.homeBase)
                                    .font(.headline)
                                    .foregroundStyle(Color.sandTeal)
                                Text("Captain \(team.captain)")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(Color.sandMuted)
                            }
                            Spacer()
                        }
                        Text(team.story)
                            .font(.callout)
                            .foregroundStyle(Color.sandInk.opacity(0.78))
                        FlowLine(items: [team.style, team.preferredFormat, "Power \(store.rosterScore(for: team))"])
                    }
                    .paperPanel()

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Roster")
                            .font(.title3.weight(.black))
                        ForEach(rosterPlayers) { player in
                            HStack(spacing: 12) {
                                Text(String(player.name.prefix(1)))
                                    .font(.headline.weight(.black))
                                    .foregroundStyle(.white)
                                    .frame(width: 42, height: 42)
                                    .background(team.accentColor)
                                    .clipShape(Circle())
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(player.name)
                                        .font(.subheadline.weight(.black))
                                    Text("\(player.nickname) • \(player.preferredFoot) foot")
                                        .font(.caption)
                                        .foregroundStyle(Color.sandMuted)
                                }
                                Spacer()
                                Text("\(player.rating)")
                                    .font(.headline.weight(.black))
                                    .foregroundStyle(Color.sandCoral)
                            }
                        }
                    }
                    .paperPanel()

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Team notes")
                            .font(.title3.weight(.black))
                        Label(team.contactNote, systemImage: "message.fill")
                            .font(.callout)
                            .foregroundStyle(Color.sandMuted)
                        ForEach(team.achievements, id: \.self) { achievement in
                            Label(achievement, systemImage: "checkmark.seal.fill")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color.sandInk)
                        }
                    }
                    .paperPanel()

                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Match context")
                                .font(.title3.weight(.black))
                            Spacer()
                            Text("\(teamMatches.count) logs")
                                .font(.caption.weight(.black))
                                .foregroundStyle(Color.sandCoral)
                        }
                        if teamMatches.isEmpty {
                            Text("No saved matches yet. Use Camp or Planner to create a match involving this squad.")
                                .font(.callout)
                                .foregroundStyle(Color.sandMuted)
                        } else {
                            ForEach(teamMatches.prefix(3)) { match in
                                HStack {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(match.mood.rawValue)
                                            .font(.subheadline.weight(.black))
                                        Text(store.location(id: match.locationID)?.name ?? "Sand field")
                                            .font(.caption)
                                            .foregroundStyle(Color.sandMuted)
                                    }
                                    Spacer()
                                    Text(match.scoreline)
                                        .font(.headline.weight(.black))
                                        .foregroundStyle(Color.sandCoral)
                                }
                            }
                        }
                    }
                    .paperPanel()
                }
                .padding(16)
            }
            .desertStage()
            .navigationTitle("Team")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct MVPBoardView: View {
    @EnvironmentObject private var store: LTSandFootballStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    if let leader = store.playerStandings.first {
                        MVPSpotlight(standing: leader)
                    }
                    ForEach(Array(store.playerStandings.dropFirst().enumerated()), id: \.element.id) { offset, standing in
                        MVPRow(rank: offset + 2, standing: standing)
                    }
                }
                .padding(16)
            }
            .desertStage()
            .navigationTitle("MVP Board")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct MVPSpotlight: View {
    let standing: PlayerStanding

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("CURRENT MVP")
                .font(.caption.weight(.black))
                .foregroundStyle(Color.sandGold)
            Text(standing.player.name)
                .font(.system(size: 38, weight: .black))
                .lineLimit(2)
            Text(standing.player.nickname)
                .font(.headline)
                .foregroundStyle(.white.opacity(0.78))
            HStack {
                MVPNumber(value: standing.score, label: "score")
                MVPNumber(value: standing.mvps, label: "MVP")
                MVPNumber(value: standing.wins, label: "wins")
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient(colors: [.sandCoral, .sandInk], startPoint: .topLeading, endPoint: .bottomTrailing))
        .foregroundStyle(.white)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

private struct MVPNumber: View {
    let value: Int
    let label: String

    var body: some View {
        VStack(spacing: 2) {
            Text("\(value)")
                .font(.headline.weight(.black))
            Text(label)
                .font(.caption2.weight(.bold))
                .foregroundStyle(.white.opacity(0.75))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

private struct MVPRow: View {
    let rank: Int
    let standing: PlayerStanding

    var body: some View {
        HStack(spacing: 12) {
            Text("#\(rank)")
                .font(.headline.weight(.black))
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(Color.sandTeal)
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 4) {
                Text(standing.player.name)
                    .font(.headline)
                Text("\(standing.player.nickname) • \(standing.player.preferredFoot) foot")
                    .font(.caption)
                    .foregroundStyle(Color.sandMuted)
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text("\(standing.score)")
                    .font(.headline.weight(.black))
                    .foregroundStyle(Color.sandCoral)
                Text("\(standing.mvps) MVP")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Color.sandMuted)
            }
        }
        .paperPanel()
    }
}

private struct MoreHubView: View {
    @EnvironmentObject private var store: LTSandFootballStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(spacing: 14) {
                            Image("SandBrandMark")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 64, height: 64)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            VStack(alignment: .leading, spacing: 4) {
                                Text("More")
                                    .font(.system(size: 36, weight: .black))
                                Text("MVP board, preferences and match tools.")
                                    .font(.callout)
                                    .foregroundStyle(Color.sandMuted)
                            }
                            Spacer()
                        }
                    }
                    .paperPanel()

                    NavigationLink {
                        MVPBoardView()
                    } label: {
                        MoreRow(icon: "medal.fill", title: "MVP Board", detail: "\(store.playerStandings.first?.player.name ?? "No leader yet") leads the sand ranking", color: .sandCoral)
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        SettingsView()
                    } label: {
                        MoreRow(icon: "slider.horizontal.3", title: "Settings", detail: "\(store.defaultMinutes)-minute sets • \(store.intensity.rawValue)", color: .sandTeal)
                    }
                    .buttonStyle(.plain)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Quick status")
                            .font(.title3.weight(.black))
                        HStack {
                            ReadinessNote(value: "\(store.bookings.count)", title: "plans")
                            ReadinessNote(value: "\(store.packedGearCount)/\(store.gear.count)", title: "kit")
                            ReadinessNote(value: "\(Int((store.safetyProgress * 100).rounded()))%", title: "safety")
                        }
                    }
                    .paperPanel()
                }
                .padding(16)
            }
            .desertStage()
            .navigationTitle("More")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct MoreRow: View {
    let icon: String
    let title: String
    let detail: String
    let color: Color

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title3.weight(.black))
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(color)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline.weight(.black))
                    .foregroundStyle(Color.sandInk)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(Color.sandMuted)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.headline.weight(.bold))
                .foregroundStyle(Color.sandMuted)
        }
        .paperPanel()
    }
}

private struct SettingsView: View {
    @EnvironmentObject private var store: LTSandFootballStore

    var body: some View {
        NavigationStack {
            Form {
                Section("Match defaults") {
                    TextField("Preferred city", text: $store.preferredCity)
                    Stepper("Set length: \(store.defaultMinutes) min", value: $store.defaultMinutes, in: 8...40, step: 2)
                    Picker("Intensity", selection: $store.intensity) {
                        ForEach(SandIntensity.allCases) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                }

                Section("Automation") {
                    Toggle("Match reminders", isOn: $store.notificationsEnabled)
                    Toggle("Auto-pick MVP suggestion", isOn: $store.autoPickMVP)
                    Toggle("Show desert safety tips", isOn: $store.showDesertTips)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.sandPapyrus)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct FlowLine: View {
    let items: [String]

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 92), spacing: 7)], alignment: .leading, spacing: 7) {
            ForEach(items, id: \.self) { item in
                Text(item)
                    .font(.caption2.weight(.bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity)
                    .background(Color.sandPapyrus)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
        }
    }
}

private struct SunCourtLines: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addEllipse(in: CGRect(x: rect.midX - 28, y: rect.midY - 28, width: 56, height: 56))
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addRoundedRect(in: rect.insetBy(dx: 8, dy: 8), cornerSize: CGSize(width: 14, height: 14))
        return path
    }
}

private extension View {
    func paperPanel() -> some View {
        self
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white.opacity(0.88))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.sandInk.opacity(0.08), lineWidth: 1))
    }

    func desertStage() -> some View {
        self
            .background(
                ZStack {
                    Color.sandPapyrus.ignoresSafeArea()
                    LinearGradient(colors: [Color.sandGold.opacity(0.24), Color.sandTeal.opacity(0.10), Color.white.opacity(0.0)], startPoint: .top, endPoint: .bottom)
                        .ignoresSafeArea()
                }
            )
    }
}

#Preview {
    LTSandFootballContentView()
}
