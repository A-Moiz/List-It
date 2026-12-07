//
//  AllListsView.swift
//  List It
//
//  Created by Abdul Moiz on 03/01/2026.
//

import SwiftUI
import EventKit

struct AllListsView: View {
    @Environment(Supabase.self) var db
    @Environment(\.colorScheme) var colorScheme
    @State var searchText: String = ""
    @State var showSettings: Bool = false
    @State var showAddListView: Bool = false
    @State var showUpdateListView: Bool = false
    @State var showWhatsNewView: Bool = false
    @State var viewingList: List?
    @State var showAlert: Bool = false
    @State var alertMode: AlertMode = .error
    @State var selectedListToDelete: List?
    @State var selectedListToUpdate: List?
    @State private var currentSort: SortOption = .oldest
    @State var columns = [
        GridItem(.flexible(), spacing: 3),
        GridItem(.flexible(), spacing: 3)
    ]
    @State private var selectedQuickAction: QuickAction?
    var filteredLists: [List] {
        db.getFilteredLists(query: searchText, sort: currentSort)
    }
    private var alertTitle: String {
        alertMode == .delete ? "Delete List?" : db.alertTitle
    }
    private var alertMessage: String {
        alertMode == .delete ? "This action cannot be undone." : db.alertMessage
    }
    @AppStorage("listDisplayStyle") private var displayStyle: ListDisplayStyle = .card
    @AppStorage("appAppearance") private var appearance: AppAppearance = .device
    
    var body: some View {
        NavigationStack {
            VStack {
                HeaderView()
                    .padding(.horizontal)
                
                PinnedListView(viewingList: $viewingList, showUpdateListView: $showUpdateListView, selectedListToDelete: $selectedListToDelete, selectedListToUpdate: $selectedListToUpdate, alertMode: $alertMode, showAlert: $showAlert, searchText: $searchText)
                    .padding(.horizontal)
                
                ListInfoSection(showAddListView: $showAddListView, currentSort: $currentSort, showWhatsNewView: $showWhatsNewView)
                    .padding(.horizontal)
                
                Rectangle()
                    .fill(colorScheme == .dark
                          ? Color.white.opacity(0.5)
                          : Color.black.opacity(0.5))
                    .frame(height: 2)
                    .padding(.horizontal)
                
                mainContentGroup
            }
            .navigationTitle("Lists")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                requestNotificationPermission()
            }
            .background(appearance.backgroundColor ?? Color(.systemGroupedBackground))
            .searchable(text: $searchText, placement: .toolbar, prompt: "Search List")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    taskStatusTitle
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        // Settings
                        Button {
                            showSettings = true
                        } label: {
                            ListButtonView(image: "gear", text: "Settings")
                        }
                        
                        Divider()
                        
                        // Create List
                        Button {
                            showAddListView = true
                        } label: {
                            Label("Create List", systemImage: "plus")
                        }
                        
                        Divider()
                        
                        // Default Lists
                        Button {
                            selectedQuickAction = .today
                        } label: {
                            Label("Today's Tasks", systemImage: "sun.max")
                        }
                        
                        Button {
                            selectedQuickAction = .tomorrow
                        } label: {
                            Label("Tomorrow's Tasks", systemImage: "sunrise")
                        }
                        
                        Button {
                            selectedQuickAction = .scheduled
                        } label: {
                            Label("Scheduled Tasks", systemImage: "calendar.badge.clock")
                        }
                        
                        Button {
                            selectedQuickAction = .priority
                        } label: {
                            Label("Priority Tasks", systemImage: "star.fill")
                        }
                        
                        Button {
                            selectedQuickAction = .completed
                        } label: {
                            Label("Completed Tasks", systemImage: "checkmark.circle")
                        }
                        
                        Button {
                            selectedQuickAction = .notCompleted
                        } label: {
                            Label("Not Completed Tasks", systemImage: "circle")
                        }
                        
                        Button {
                            selectedQuickAction = .overdue
                        } label: {
                            Label("Overdue Tasks", systemImage: "exclamationmark.circle")
                        }
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker("Sort Lists", selection: $currentSort) {
                            Label("Oldest", systemImage: "calendar").tag(SortOption.oldest)
                            Label("Newest", systemImage: "calendar.badge.plus").tag(SortOption.newest)
                            Label("A-Z", systemImage: "textformat.characters").tag(SortOption.alphabeticalAZ)
                            Label("Z-A", systemImage: "textformat.characters").tag(SortOption.alphabeticalZA)
                        }
                    } label: {
                        Label("Sort", systemImage: "arrow.up.arrow.down.circle")
                    }
                }
            }
            .alert(alertTitle, isPresented: $showAlert) {
                if alertMode == .delete {
                    Button("Delete", role: .destructive) {
                        performDelete()
                    }
                    Button("Cancel", role: .cancel) { }
                } else {
                    Button("OK", role: .cancel) { }
                }
            } message: {
                Text(alertMessage)
            }
            .navigationDestination(item: $viewingList) { list in
                ListDetailView(list: list)
            }
            .navigationDestination(item: $selectedQuickAction) { action in
                switch action {
                case .today:
                    TodayView()
                case .tomorrow:
                    TomorrowView()
                case .scheduled:
                    ScheduledView()
                case .priority:
                    PriorityView()
                case .completed:
                    CompletedView()
                case .notCompleted:
                    NotCompletedView()
                case .overdue:
                    OverdueView()
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
                    .presentationDetents([.medium, .large])
            }
            .sheet(isPresented: $showAddListView) {
                AddListView(lists: filteredLists)
                    .presentationDetents([.medium, .large])
                    .interactiveDismissDisabled()
            }
            .sheet(item: $selectedListToUpdate) { list in
                UpdateListView(list: list)
                    .presentationDetents([.medium])
                    .interactiveDismissDisabled()
            }
            .sheet(isPresented: $showWhatsNewView) {
                WhatsNewView()
                    .presentationDetents([.medium, .large])
            }
        }
    }
    
    @ViewBuilder
    private var mainContentGroup: some View {
        Group {
            if filteredLists.isEmpty {
                ScrollView {
                    ContentUnavailableView {
                        Label("No Lists", systemImage: "checklist")
                    } description: {
                        Text("Create a List to start organising your tasks and notes.")
                    } actions: {
                        Button {
                            showAddListView = true
                        } label: {
                            HStack {
                                Image(systemName: "plus")
                                Text("Create List")
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            } else {
                switch displayStyle {
                case .card:
                    ScrollView {
                        cardGrid
                    }
                    .padding(.horizontal)
                case .list:
                    rowList
                }
            }
        }
    }
    
    // MARK: - List Context menu
    @ViewBuilder
    private func listContextMenu(for list: List) -> some View {
        Button {
            Task {
                await db.updateListPin(list: list, isPinned: !list.isPinned)
            }
        } label: {
            Label(
                list.isPinned ? "Unpin List" : "Pin List",
                systemImage: list.isPinned ? "pin.slash" : "pin"
            )
        }
        
        Button {
            selectedListToUpdate = list
            showUpdateListView = true
        } label: {
            Label("Update List", systemImage: "pencil")
        }
        
        Button(role: .destructive) {
            selectedListToDelete = list
            alertMode = .delete
            showAlert = true
        } label: {
            Label("Delete List", systemImage: "trash")
        }
    }
    
    // MARK: - List card style
    @ViewBuilder
    private var cardGrid: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(filteredLists) { list in
                ListView(list: list)
                    .id("\(list.id)-\(list.listName)-\(list.bgColorHex)")
                    .onTapGesture {
                        viewingList = list
                    }
                    .contextMenu {
                        listContextMenu(for: list)
                    }
            }
        }
        .padding(.top)
    }
    
    // MARK: - List row style
    @ViewBuilder
    private var rowList: some View {
        SwiftUI.List {
            ForEach(filteredLists) { list in
                ListRowView(list: list)
                    .id("\(list.id)-\(list.listName)-\(list.bgColorHex)")
                    .onTapGesture {
                        viewingList = list
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            selectedListToDelete = list
                            alertMode = .delete
                            showAlert = true
                        } label: {
                            Label("Delete", systemImage: "trash.fill")
                        }
                        
                        Button {
                            selectedListToUpdate = list
                            showUpdateListView = true
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        .tint(.blue)
                        
                        Button {
                            Task { await db.updateListPin(list: list, isPinned: !list.isPinned) }
                        } label: {
                            Label {
                                Text(list.isPinned ? "Unpin" : "Pin")
                            } icon: {
                                Image(systemName: list.isPinned ? "pin.slash.fill" : "pin.fill")
                            }
                        }
                        .tint(.orange)
                    }
                    .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }
    
    // MARK: - Task status in the navigation bar
    private struct TaskStatusSummary {
        let text: String
        let icon: String
        let color: Color
        /// Where tapping the title goes. nil when there is nothing to open.
        let destination: QuickAction?
    }
    
    /// The most urgent thing to know, in as few words as fit in a title: how
    /// many tasks are overdue, else how many are due today, else that nothing
    /// is. The wording never changes length much, which a task's own title
    /// would. "Overdue" means the due day has passed, as on the Overdue screen.
    private var taskStatus: TaskStatusSummary {
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: Date())
        let openTasks = db.tasks.filter { !$0.isCompleted && !$0.isDeleted }
        
        let overdue = openTasks.filter { task in
            guard let due = task.dueDate else { return false }
            return calendar.startOfDay(for: due) < startOfToday
        }.count
        
        if overdue > 0 {
            return TaskStatusSummary(
                text: "\(overdue) \(overdue == 1 ? "task" : "tasks") overdue",
                icon: "exclamationmark.circle.fill",
                color: .red,
                destination: .overdue
            )
        }
        
        let dueToday = openTasks.filter { task in
            guard let due = task.dueDate else { return false }
            return calendar.isDateInToday(due)
        }.count
        
        if dueToday > 0 {
            return TaskStatusSummary(
                text: "\(dueToday) \(dueToday == 1 ? "task" : "tasks") due today",
                icon: "sun.max.fill",
                color: .orange,
                destination: .today
            )
        }
        
        return TaskStatusSummary(
            text: "All caught up",
            icon: "checkmark.circle.fill",
            color: .green,
            destination: nil
        )
    }
    
    // Tapping the title opens the screen that lists what it is counting.
    @ViewBuilder
    private var taskStatusTitle: some View {
        let status = taskStatus
        let label = HStack(spacing: 6) {
            Image(systemName: status.icon)
                .foregroundStyle(status.color)
            
            Text(status.text)
                .font(.headline)
        }
        
        if let destination = status.destination {
            Button {
                selectedQuickAction = destination
            } label: {
                label
            }
            .buttonStyle(.plain)
            .accessibilityHint("Opens these tasks")
        } else {
            label
        }
    }
    
    // MARK: - Delete List
    func performDelete() {
        guard let listToDelete = selectedListToDelete else {
            alertMode = .error
            db.setError(title: "Error", message: "No List selected for deletion")
            showAlert = true
            return
        }
        
        Task {
            let success = await db.deleteList(list: listToDelete)
            
            if !success {
                await MainActor.run {
                    alertMode = .error
                    showAlert = true
                }
            }
        }
    }
    
    // MARK: - Requesting Permissions
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Permission error: \(error)")
            }
            print("Permission granted: \(granted)")
        }
    }
}

// MARK: - Lists view (card)
struct ListView: View {
    @Environment(Supabase.self) private var db
    var list: List
    private let cornerRadius: CGFloat = 12
    private var metrics: ListMetrics {
        ListMetrics(
            list: list,
            collections: db.collections,
            tasks: db.tasks,
            notes: db.notes
        )
    }
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                ListCardTitle(name: list.listName)
                    .padding(.vertical, 12)
            }
            .padding(.leading, 14)
            .padding(.trailing, 12)
            .frame(maxWidth: .infinity, minHeight: 62, alignment: .leading)
            
            LedgerStrip(color: list.bgColor) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(metrics.summary)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    
                    if metrics.tasks > 0 {
                        Text("\(metrics.done) of \(metrics.tasks) tasks done")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.primary)
                        
                        LedgerProgress(fraction: metrics.fraction, color: list.bgColor)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
            }
        }
        .listCardSurface(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous),
            color: list.bgColor
        )
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Lists view (row)
struct ListRowView: View {
    @Environment(Supabase.self) private var db
    var list: List
    private let cornerRadius: CGFloat = 14
    private var metrics: ListMetrics {
        ListMetrics(
            list: list,
            collections: db.collections,
            tasks: db.tasks,
            notes: db.notes
        )
    }
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                ListCardTitle(name: list.listName)
                    .padding(.vertical, 8)
                
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .overlay(alignment: .leading) {
                UnevenRoundedRectangle(
                    cornerRadii: .init(
                        topLeading: 0,
                        bottomLeading: 0,
                        bottomTrailing: 2,
                        topTrailing: 2
                    )
                )
                .fill(list.bgColor)
                .frame(width: 4, height: 22)
            }
            
            LedgerStrip(color: list.bgColor) {
                VStack(alignment: .leading, spacing: 4) {
                    if metrics.tasks > 0 {
                        HStack(spacing: 8) {
                            Text(metrics.summary)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                            
                            Spacer(minLength: 8)
                            
                            Text("\(metrics.done) of \(metrics.tasks) tasks done")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.primary)
                        }
                        
                        LedgerProgress(fraction: metrics.fraction, color: list.bgColor)
                    } else {
                        Text(metrics.summary)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }
        }
        .listCardSurface(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous),
            color: list.bgColor
        )
        .accessibilityElement(children: .combine)
    }
}

// MARK: - List info
struct ListInfo: View {
    var list: List
    @Environment(Supabase.self) var db
    var isPinnedList: Bool
    var isRowView: Bool
    
    var body: some View {
        if isRowView {
            VStack(alignment: .leading, spacing: 5) {
                Text(list.listName)
                    .font(.system(size: 10, weight: .semibold))
                    .lineLimit(3)
                    .multilineTextAlignment(.center)
                
                let taskCount = db.tasks.filter { $0.listID == list.id && !$0.isDeleted && !$0.isCompleted }.count
                let noteCount = db.notes.filter { $0.listID == list.id && !$0.isDeleted }.count
                
                if !list.isDefault && !isPinnedList {
                    Text("\(taskCount) \(taskCount == 1 ? "Task" : "Tasks") • \(noteCount) \(noteCount == 1 ? "Note" : "Notes")")
                        .font(.system(size: 8))
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 2) {
                Text(list.listName)
                    .font(.system(size: 10, weight: .semibold))
                    .lineLimit(3)
                    .multilineTextAlignment(.center)
                
                let taskCount = db.tasks.filter { $0.listID == list.id && !$0.isDeleted && !$0.isCompleted }.count
                let noteCount = db.notes.filter { $0.listID == list.id && !$0.isDeleted }.count
                
                if !list.isDefault && !isPinnedList {
                    Text("\(taskCount) \(taskCount == 1 ? "Task" : "Tasks") • \(noteCount) \(noteCount == 1 ? "Note" : "Notes")")
                        .font(.system(size: 8))
                }
            }
        }
    }
}

// MARK: - List info section
struct ListInfoSection: View {
    @Binding var showAddListView: Bool
    @Binding var currentSort: SortOption
    @Environment(Supabase.self) var db
    @Binding var showWhatsNewView: Bool
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text("Your Lists")
                    .font(.system(size: 24, weight: .bold))
                
                Text(String((db.lists).count))
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(Color.orange)
                    )
                
                Spacer()
            }
            
            Button {
                showWhatsNewView = true
            } label: {
                HStack {
                    Image(systemName: "sparkles")
                    Text("See what's new")
                }
            }
        }
    }
}

// MARK: - Lists header view
struct HeaderView: View {
    @Environment(Supabase.self) var db
    
    var body: some View {
        HStack {
            if let user = db.currentUser {
                Text(user.name)
                    .font(.system(size: 20, weight: .bold))
            } else {
                Text("Loading...")
                    .font(.system(size: 20, weight: .bold))
            }
            
            Spacer()
        }
    }
}

// MARK: - List Button view
struct ListButtonView: View {
    @Environment(\.colorScheme) var colorScheme
    @State var image: String
    @State var text: String
    
    var body: some View {
        HStack {
            Image(systemName: image)
            Text(text)
                .font(.system(size: 14, weight: .regular))
        }
        .foregroundStyle(colorScheme == .dark ? .white : .black)
        .padding(10)
        .background(
            Capsule()
                .fill(colorScheme == .dark ? .white.opacity(0.1) : .black.opacity(0.05))
                .overlay(
                    Capsule()
                        .strokeBorder(colorScheme == .dark ? .white.opacity(0.2) : .black.opacity(0.1), lineWidth: 2)
                )
        )
    }
}

// MARK: - Pinned Lists View
struct PinnedListView: View {
    @Environment(Supabase.self) var db
    @Binding var viewingList: List?
    @Environment(\.colorScheme) var colorScheme
    @Binding var showUpdateListView: Bool
    @Binding var selectedListToDelete: List?
    @Binding var selectedListToUpdate: List?
    @Binding var alertMode: AlertMode
    @Binding var showAlert: Bool
    @Binding var searchText: String
    var pinnedLists: [List] {
        db.pinnedLists(query: searchText)
    }
    
    var body: some View {
        Group {
            if !pinnedLists.isEmpty {
                VStack(alignment: .leading, spacing: 16) {
                    PinnedHeaderView(pinnedLists: pinnedLists)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(pinnedLists) { list in
                                PinnedListCard(list: list)
                                    .id("\(list.id)-\(list.listName)-\(list.bgColorHex)")
                                    .onTapGesture { viewingList = list }
                                    .contextMenu {
                                        if list.isDefault {
                                            Button {
                                                Task {
                                                    await db.updateListPin(list: list, isPinned: !list.isPinned)
                                                }
                                            } label: {
                                                Label(
                                                    list.isPinned ? "Unpin List" : "Pin List",
                                                    systemImage: list.isPinned ? "pin.slash" : "pin"
                                                )
                                            }
                                        } else {
                                            Button {
                                                Task {
                                                    await db.updateListPin(list: list, isPinned: !list.isPinned)
                                                }
                                            } label: {
                                                Label(
                                                    list.isPinned ? "Unpin List" : "Pin List",
                                                    systemImage: list.isPinned ? "pin.slash" : "pin"
                                                )
                                            }
                                            
                                            Button {
                                                selectedListToUpdate = list
                                                showUpdateListView = true
                                            } label: {
                                                Label("Update List", systemImage: "pencil")
                                            }
                                            
                                            Button(role: .destructive) {
                                                selectedListToDelete = list
                                                alertMode = .delete
                                                showAlert = true
                                            } label: {
                                                Label("Delete List", systemImage: "trash")
                                            }
                                        }
                                    }
                            }
                        }
                        .padding(.horizontal, 1)
                    }
                }
            }
        }
    }
}

// MARK: - Pinned header section
struct PinnedHeaderView: View {
    let pinnedLists: [List]
    
    var body: some View {
        HStack {
            Text("Pinned Lists")
                .font(.system(size: 24, weight: .bold))
            
            Text(String((pinnedLists).count))
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(Color.orange)
                )
            
            Spacer()
        }
    }
}

// MARK: - Pinned Lists card
struct PinnedListCard: View {
    @Environment(Supabase.self) private var db
    let list: List
    var width: CGFloat = 150
    private let shape = UnevenRoundedRectangle(
        topLeadingRadius: 18,
        bottomLeadingRadius: 18,
        bottomTrailingRadius: 18,
        topTrailingRadius: 8,
        style: .circular
    )
    private var metrics: ListMetrics {
        ListMetrics(
            list: list,
            collections: db.collections,
            tasks: db.tasks,
            notes: db.notes
        )
    }
    private var status: String {
        if list.isDefault { return "Default list" }
        if metrics.tasks == 0 { return "No tasks" }
        return "\(metrics.done) of \(metrics.tasks) tasks done"
    }
    
    var body: some View {
        VStack(spacing: 0) {
            ListCardTitle(name: list.listName, compact: true)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            
            LedgerStrip(color: list.bgColor) {
                Text(status)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity, minHeight: 32, alignment: .leading)
            }
        }
        .frame(width: width)
        .listCardSurface(shape, color: list.bgColor)
        .accessibilityElement(children: .combine)
    }
}
