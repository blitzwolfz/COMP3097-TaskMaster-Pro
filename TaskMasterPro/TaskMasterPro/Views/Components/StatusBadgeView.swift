import SwiftUI

struct StatusBadgeView: View {
    let status: String

    var backgroundColor: Color {
        switch status {
        case "Done":
            return .green
        case "In Progress":
            return .blue
        case "Pending":
            return Color(.systemGray)
        case "Overdue":
            return .red
        default:
            return Color(.systemGray)
        }
    }

    var body: some View {
        Text(status)
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(backgroundColor)
            .cornerRadius(8)
    }
}
