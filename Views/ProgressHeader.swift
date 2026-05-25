import SwiftUI

struct ProgressHeader: View {
    let index: Int
    let total: Int

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("問題 \(index + 1) / \(total)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding(.horizontal, 20)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(.systemGray5))
                        .frame(height: 6)
                    Capsule()
                        .fill(Color.blue.gradient)
                        .frame(width: total > 0 ? geo.size.width * CGFloat(index + 1) / CGFloat(total) : 0, height: 6)
                        .animation(.easeInOut, value: index)
                }
            }
            .frame(height: 6)
            .padding(.horizontal, 20)
        }
        .padding(.top, 12)
        .padding(.bottom, 8)
    }
}
