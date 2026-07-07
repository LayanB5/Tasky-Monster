import SwiftUI
import UIKit
import AVKit

struct ContentView: View {
    // 🧠 استقبال اسم الوحش من الصفحة الأولى
    var monsterName: String

    @State private var tasks: [Task] = []
    @State private var showSheet = false
    @State private var taskBeingEdited: Task? = nil

    @State private var currentMonsterIndex = 0
    @State private var isAnimatingMonster = false

    // 🎉 Celebration Video
    @State private var showCelebrationVideo = false

    var sortedTasks: [Task] {
        tasks.sorted { !$0.isCompleted && $1.isCompleted }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // 🌿 خلفية متدرجة
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.96, green: 0.98, blue: 0.96),
                        Color(red: 0.93, green: 0.97, blue: 0.93)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .edgesIgnoringSafeArea(.all)

                VStack(spacing: 12) {
                    // 🧠 عرض اسم الوحش في الأعلى
                    Text(monsterName.isEmpty ? "Monster" : monsterName)
                        .font(.system(size: 30, weight: .heavy))
                        .kerning(2)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 50)

                    Spacer(minLength: 0)

                    // 🧟‍♂️ الوحش
                    Image("Books\(currentMonsterIndex)")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 350, height: 480)
                        .animation(.easeInOut(duration: 0.2), value: currentMonsterIndex)

                    // 📝 قائمة المهام
                    List {
                        ForEach(sortedTasks) { task in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(task.name)
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                }

                                Spacer()

                                // ✅ Checkbox
                                Button(action: {
                                    if let index = tasks.firstIndex(where: { $0.id == task.id }) {
                                        tasks[index].isCompleted.toggle()
                                        playHaptic(style: .light)

                                        if tasks[index].isCompleted {
                                            triggerMonsterReverseAnimation()
                                        } else {
                                            triggerMonsterAnimation()
                                        }

                                        // ✅ تشغيل الفيديو عند إنهاء جميع المهام
                                        let allCompleted = !tasks.isEmpty && tasks.allSatisfy { $0.isCompleted }
                                        if allCompleted {
                                            showCelebrationVideo = true
                                        }
                                    }
                                }) {
                                    Image(systemName: task.isCompleted ? "checkmark.square.fill" : "square")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 26, height: 26)
                                        .foregroundColor(
                                            task.isCompleted ? priorityColor(for: task.priority) : .gray.opacity(0.5)
                                        )
                                        .animation(.easeInOut(duration: 0.2), value: task.isCompleted)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                ZStack {
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color.white)
                                        .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)

                                    HStack {
                                        Spacer()
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                priorityColor(for: task.priority).opacity(0.25),
                                                priorityColor(for: task.priority).opacity(0.05)
                                            ]),
                                            startPoint: .trailing,
                                            endPoint: .leading
                                        )
                                        .frame(width: 100)
                                        .clipShape(RoundedRectangle(cornerRadius: 16))
                                    }
                                }
                            )
                            .contentShape(Rectangle())
                            .onTapGesture { taskBeingEdited = task }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    removeTask(task)
                                    playHaptic(style: .medium)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                            .listRowSeparator(.hidden)
                            .listRowInsets(.init(top: 8, leading: 12, bottom: 8, trailing: 12))
                            .listRowBackground(Color.clear)
                        }
                    }
                    .listStyle(.plain)
                }

                // ➕ زر الإضافة
                VStack {
                    HStack {
                        Spacer()
                        Button(action: { showSheet = true }) {
                            Image(systemName: "plus")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.black)
                                .padding()
                                .background(
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                gradient: Gradient(colors: [Color.white, Color.blue.opacity(0.2)]),
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                        )
                                        .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
                                )
                        }
                        .padding(.trailing, 20)
                        .padding(.top, 20)
                    }
                    Spacer()
                }

                // 🎬 فيديو الاحتفال يغطي الشاشة مؤقتاً
                if showCelebrationVideo {
                    CelebrationVideoView(videoName: "done") {
                        showCelebrationVideo = false
                        // بعد الفيديو احذف كل المهام
                        tasks.removeAll()
                        currentMonsterIndex = 0
                    }
                    .transition(.opacity)
                    .zIndex(2)
                }
            }
            .sheet(isPresented: $showSheet) {
                TaskSheetView(
                    tasks: $tasks,
                    onTaskAdded: triggerMonsterAnimation,
                    onHapticFeedback: playSuccessHaptic
                )
                .presentationDetents([PresentationDetent.medium, PresentationDetent.large])
            }
            .sheet(item: $taskBeingEdited) { task in
                EditTaskSheetView(task: task, tasks: $tasks)
                    .presentationDetents([PresentationDetent.medium, PresentationDetent.large])
            }
        }
    }

    // MARK: - Helpers
    func removeTask(_ task: Task) {
        if let idx = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks.remove(at: idx)
        }
    }

    func priorityColor(for priority: String) -> Color {
        switch priority {
        case "High": return .red
        case "Mid": return .yellow
        case "Low": return .green
        default: return .gray
        }
    }

    func triggerMonsterAnimation() {
        let totalTasks = tasks.count
        if totalTasks >= 10 {
            withAnimation(.easeInOut(duration: 0.9)) {
                currentMonsterIndex = 10
            }
            return
        }
        var nextIndex = currentMonsterIndex + 1
        if nextIndex > 10 { nextIndex = 10 }
        withAnimation(.easeInOut(duration: 0.3)) {
            currentMonsterIndex = nextIndex
        }
    }

    func triggerMonsterReverseAnimation() {
        let remainingUncompleted = tasks.filter { !$0.isCompleted }.count
        if remainingUncompleted == 0 {
            withAnimation(.easeInOut(duration: 0.5)) {
                currentMonsterIndex = 0
            }
        } else {
            var nextIndex = currentMonsterIndex - 1
            if nextIndex < 1 { nextIndex = 1 }
            withAnimation(.easeInOut(duration: 0.4)) {
                currentMonsterIndex = nextIndex
            }
        }
    }

    func playHaptic(style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }

    func playSuccessHaptic() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    // MARK: - Task model
    struct Task: Identifiable {
        let id = UUID()
        var name: String
        var priority: String
        var isCompleted: Bool = false
    }

    // MARK: - Priority Button
    struct PriorityButton: View {
        let title: String
        let isSelected: Bool
        let action: () -> Void

        var fillColor: Color {
            switch title {
            case "High": return .red
            case "Mid": return .yellow
            case "Low": return .green
            default: return .gray
            }
        }

        var body: some View {
            Button(action: action) {
                Text(title)
                    .fontWeight(isSelected ? .bold : .regular)
                    .foregroundColor(.white)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 20)
                    .background(
                        Capsule()
                            .fill(fillColor.opacity(isSelected ? 1.0 : 0.6))
                    )
                    .scaleEffect(isSelected ? 1.1 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - CelebrationVideoView
struct CelebrationVideoView: View {
    let player: AVPlayer
    let onFinish: () -> Void

    init(videoName: String, onFinish: @escaping () -> Void) {
        if let url = Bundle.main.url(forResource: videoName, withExtension: "mp4") {
            self.player = AVPlayer(url: url)
        } else {
            self.player = AVPlayer()
            print("⚠️ لم يتم العثور على \(videoName).mp4")
        }
        self.onFinish = onFinish
    }

    var body: some View {
        ZStack {
            VideoPlayer(player: player)
                .ignoresSafeArea()
                .onAppear {
                    player.play()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                        player.pause()
                        onFinish()
                    }
                }
        }
    }
}

// MARK: - TaskSheetView
struct TaskSheetView: View {
    @Binding var tasks: [ContentView.Task]
    var onTaskAdded: () -> Void
    var onHapticFeedback: () -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var selectedTaskName: String = "Select Task"
    @State private var otherTaskName: String = ""
    @State private var selectedPriority: String = ""
    @State private var showPriorityError: Bool = false
    @State private var showTaskNameError: Bool = false

    let taskOptions = ["Final Exam", "Quiz", "HomeWork", "Mid Exam", "Project", "Other"]
    let priorities = ["High", "Mid", "Low"]

    var body: some View {
        VStack(spacing: 30) {
            Text("Add Task")
                .font(.title)
                .fontWeight(.bold)
                .padding(.top, 40)

            Menu {
                ForEach(taskOptions, id: \.self) { option in
                    Button(option) {
                        selectedTaskName = option
                        showTaskNameError = false
                    }
                }
            } label: {
                HStack {
                    Text(selectedTaskName)
                        .foregroundColor(selectedTaskName == "Select Task" ? .gray : .primary)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundColor(.gray)
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 8).stroke(Color.gray))
            }
            .padding(.horizontal)

            if selectedTaskName == "Other" {
                TextField("Enter task name", text: $otherTaskName)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)
                    .onChange(of: otherTaskName) {
                        showTaskNameError = false
                    }
            }

            if showTaskNameError {
                Text("⚠️ Please choose or enter a task name before adding.")
                    .foregroundColor(.red)
                    .font(.footnote)
            }

            Text("Choose your task priority:")
                .font(.headline)

            HStack(spacing: 15) {
                ForEach(priorities, id: \.self) { priority in
                    ContentView.PriorityButton(title: priority, isSelected: selectedPriority == priority) {
                        selectedPriority = priority
                        showPriorityError = false
                    }
                }
            }

            if showPriorityError {
                Text("⚠️ Please select a priority before adding the task.")
                    .foregroundColor(.red)
                    .font(.footnote)
                    .padding(.top, -8)
            }

            Spacer()

            Button(action: {
                let isTaskNameValid = (selectedTaskName != "Select Task") &&
                    !(selectedTaskName == "Other" && otherTaskName.trimmingCharacters(in: .whitespaces).isEmpty)

                if !isTaskNameValid {
                    showTaskNameError = true
                }

                if selectedPriority.isEmpty {
                    showPriorityError = true
                }

                if isTaskNameValid && !selectedPriority.isEmpty {
                    let taskName = (selectedTaskName == "Other") ? otherTaskName : selectedTaskName
                    let newTask = ContentView.Task(name: taskName, priority: selectedPriority)
                    tasks.append(newTask)
                    onHapticFeedback()
                    onTaskAdded()
                    dismiss()
                }
            }) {
                Text("Add")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 120, height: 44)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.blue)
                            .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                    )
            }
        }
    }
}

// MARK: - EditTaskSheetView
struct EditTaskSheetView: View {
    var task: ContentView.Task
    @Binding var tasks: [ContentView.Task]
    @Environment(\.dismiss) private var dismiss

    @State private var editedTaskName: String = ""
    @State private var editedPriority: String = ""
    @State private var showPriorityError = false

    let priorities = ["High", "Mid", "Low"]

    var body: some View {
        VStack(spacing: 30) {
            Text("Edit Task")
                .font(.title)
                .fontWeight(.bold)
                .padding(.top, 40)

            TextField("Task Name", text: $editedTaskName)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)

            Text("Choose your task priority:")
                .font(.headline)

            HStack(spacing: 15) {
                ForEach(priorities, id: \.self) { priority in
                    ContentView.PriorityButton(title: priority, isSelected: editedPriority == priority) {
                        editedPriority = priority
                        showPriorityError = false
                    }
                }
            }

            if showPriorityError {
                Text("⚠️ Please select a priority before saving.")
                    .foregroundColor(.red)
                    .font(.footnote)
                    .padding(.top, -8)
            }

            Spacer()

            Button(action: {
                if editedPriority.isEmpty {
                    showPriorityError = true
                } else if let index = tasks.firstIndex(where: { $0.id == task.id }) {
                    tasks[index].name = editedTaskName
                    tasks[index].priority = editedPriority
                    dismiss()
                }
            }) {
                Text("Save")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 120, height: 44)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.blue)
                            .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                    )
            }
        }
        .onAppear {
            editedTaskName = task.name
            editedPriority = task.priority
        }
    }
}

#Preview {
    ContentView(monsterName: "Bebo")
}

