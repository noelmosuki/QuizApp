import SwiftUI

struct HomeView: View {
    @StateObject private var vm: HomeViewModel
    @StateObject private var quizVM: QuizViewModel
    private let service = FirestoreService()

    @State private var selectedCategory: QuizCategory = .toeic
    @State private var selectedMode: QuizMode? = nil

    init() {
        let svc = FirestoreService()
        _vm = StateObject(wrappedValue: HomeViewModel(service: svc))
        _quizVM = StateObject(wrappedValue: QuizViewModel(service: svc))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // カテゴリセグメント
                Picker("カテゴリ", selection: $selectedCategory) {
                    ForEach(QuizCategory.allCases, id: \.self) { cat in
                        Text(cat.displayName).tag(cat)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)
                .padding(.top, 24)
                .onChange(of: selectedCategory) { _, new in
                    Task { await vm.loadStats(category: new) }
                }

                // 統計
                VStack(spacing: 8) {
                    if vm.isLoading {
                        ProgressView()
                            .frame(height: 80)
                    } else {
                        HStack(spacing: 40) {
                            StatView(label: "残り問題", value: vm.remaining)
                            StatView(label: "習得済み", value: vm.learned)
                        }
                        .padding(.top, 32)
                    }
                }
                .frame(height: 100)

                Spacer()

                // モードボタン
                VStack(spacing: 16) {
                    ModeButton(title: "通常モード", subtitle: "未出題から順番に", color: .blue) {
                        selectedMode = .normal
                    }
                    ModeButton(title: "復習モード", subtitle: "間違えた問題を優先", color: .orange) {
                        selectedMode = .review
                    }
                    ModeButton(title: "ランダム", subtitle: "シャッフルして出題", color: .green) {
                        selectedMode = .random
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 48)
            }
            .navigationTitle("クイズ")
            .navigationDestination(item: $selectedMode) { mode in
                QuizContainerView(vm: quizVM, category: selectedCategory, mode: mode)
            }
            .task(id: selectedCategory) {
                await vm.loadStats(category: selectedCategory)
            }
        }
    }
}

struct StatView: View {
    let label: String
    let value: Int

    var body: some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(.system(size: 40, weight: .bold, design: .rounded))
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}

struct ModeButton: View {
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(.white.opacity(0.8))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            .background(color.gradient)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

extension QuizMode: Hashable {}
