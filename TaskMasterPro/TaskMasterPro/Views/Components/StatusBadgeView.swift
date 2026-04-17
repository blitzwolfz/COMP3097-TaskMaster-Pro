//
//  StatusBadgeView.swift
//  TaskMaster Pro
//
//  COMP3097 - Mobile Application Development II
//  Group 2:
//    Samin Qureshi       (101534641)
//    Pierre-Anthony Eid  (101529840)
//    Soman Ahmad         (100974825)
//
//  Small coloured badge displaying a task's status. Colour is derived
//  from the status string (Done, In Progress, Pending, Overdue).
//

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
        Text(status.uppercased())
            .font(.system(size: 10, weight: .bold))
            .tracking(0.5)
            .foregroundColor(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(backgroundColor)
            .cornerRadius(8)
    }
}
