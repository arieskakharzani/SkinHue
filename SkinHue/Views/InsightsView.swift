//
//  InsightsView.swift
//  SkinHue
//
//  Created by Arieska Kharzani on 19/06/26.
//

import SwiftUI
import SwiftData
import Charts

struct InsightsView: View {
    @Query(sort: \SkinLog.date, order: .forward) private var allLogs: [SkinLog]
    @Query private var allSteps: [RoutineStep]
    
    let emojis = ["🤩", "😊", "🙂", "😐", "😓"]

    private var gridStyle: StrokeStyle {
        StrokeStyle(lineWidth: 0.5)
    }
    
    private var dashedGridStyle: StrokeStyle {
        StrokeStyle(lineWidth: 0.5, dash: [2, 2])
    }
    
    private var routinesCompletedCount: Int {
        allSteps.reduce(0) { $0 + $1.completedSlots }
    }
    
    private var daysMissedCount: Int {
        guard !allLogs.isEmpty else { return 0 }
        return max(0, 7 - allLogs.count)
    }
    
    private var averageConsistency: Int {
        let totalSlots = allSteps.reduce(0) { $0 + $1.totalSlots }
        guard totalSlots > 0 else { return 0 }
        let completed = allSteps.reduce(0) { $0 + $1.completedSlots }
        return Int((Double(completed) / Double(totalSlots)) * 100)
    }
    
    var body: some View {
        ZStack {
            AppBackground()
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 16) {
                    Text("Insights")
                        .font(.title).bold()
                        .foregroundColor(.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 16)
                    
                    HStack(spacing: 16) {
                        ZStack {
                            Circle().stroke(Color.green.opacity(0.1), lineWidth: 6)
                            Circle()
                                .trim(from: 0.0, to: CGFloat(Double(averageConsistency) / 100.0))
                                .stroke(Color.green, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                                .rotationEffect(Angle(degrees: -90))
                            
                            Text(averageConsistency >= 80 ? "🤩" : averageConsistency >= 50 ? "😊" : "😐")
                                .font(.title)
                        }
                        .frame(width: 70, height: 70)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Your Skin Journey").font(.footnote).foregroundColor(.textSecondary)
                            Text(averageConsistency >= 75 ? "Excellent Progress!" : "Keep It Up!").font(.body).bold().foregroundColor(.green)
                            Text("Let's complete more routines.").font(.footnote).foregroundColor(.textSecondary)
                        }
                        .padding()
                        Spacer()
                    }
                    .padding(16)
                    .background(Color.white)
                    .cornerRadius(24)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 6)
                    
                    HStack(spacing: 10) {
                        miniStatCard(value: "\(routinesCompletedCount)", label: "Routines\nDone", color: .green, bg: Color(hex: "E8F5E9"))
                        miniStatCard(value: "\(daysMissedCount)", label: "Days\nMissed", color: .statusDanger, bg: Color(hex: "FFEBEE"))
                        miniStatCard(value: "\(averageConsistency)%", label: "Avg\nConsistency", color: .themePrimary, bg: Color(hex: "F3E5F5"))
                    }
                    .padding(16)
                    .background(Color.white)
                    .cornerRadius(24)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 6)
                    
                    VStack(alignment: .leading, spacing: 14) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Skin Condition Trend").font(.body).bold().foregroundColor(.textPrimary)
                            Text("Based on your logs").font(.footnote).foregroundColor(.textSecondary)
                        }
                        
                        HStack(alignment: .top, spacing: 12) {
                            VStack(spacing: 0) {
                                ForEach(emojis, id: \.self) { emoji in
                                    Text(emoji)
                                        .font(.subheadline)
                                        .frame(maxHeight: .infinity)
                                }
                            }
                            .frame(height: 110)
                            
                            VStack(spacing: 6) {
                                if allLogs.isEmpty {
                                    ZStack {
                                        VStack(spacing: 0) {
                                            ForEach(0..<4, id: \.self) { _ in
                                                Divider()
                                                Spacer()
                                            }
                                        }
                                        Text("No Data Logged").font(.caption).foregroundColor(.textSecondary)
                                    }
                                    .frame(height: 120)
                                } else {
                                    Chart {
                                        ForEach(allLogs) { log in
                                            LineMark(
                                                x: .value("Date", log.date, unit: .day),
                                                y: .value("Condition", log.conditionIndex)
                                            )
                                            .interpolationMethod(.catmullRom)
                                            .foregroundStyle(Color.themePrimary)
                                            .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                                            
                                            PointMark(
                                                x: .value("Date", log.date, unit: .day),
                                                y: .value("Condition", log.conditionIndex)
                                            )
                                            .foregroundStyle(Color.themePrimary)
                                        }
                                    }
                                    .chartYScale(domain: 0...4)
                                    .chartYAxis {
                                        AxisMarks(values: [0, 1, 2, 3]) { _ in
                                            AxisGridLine(stroke: gridStyle).foregroundStyle(Color.gray.opacity(0.3))
                                        }
                                    }
                                    .chartXAxis {
                                        AxisMarks(values: .stride(by: .day)) { value in
                                            AxisGridLine(stroke: dashedGridStyle).foregroundStyle(Color.gray.opacity(0.3))
                                            if let date = value.as(Date.self) {
                                                AxisValueLabel { Text(date, format: .dateTime.day()) }
                                            }
                                        }
                                    }
                                    .frame(height: 120)
                                }
                                
                                HStack {
                                    if allLogs.isEmpty {
                                        Text("Let's add some skin logs first!").font(.system(size: 10)).foregroundColor(.textSecondary).frame(maxWidth: .infinity)
                                    } else {
                                        Text("Timeline Progress (Days)").font(.system(size: 10, weight: .medium)).foregroundColor(.textSecondary).frame(maxWidth: .infinity, alignment: .center)
                                    }
                                }
                            }
                        }
                    }
                    .padding(16)
                    .background(Color.white)
                    .cornerRadius(24)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 6)
                }
                .padding(.horizontal, 16)
            }
        }
    }
    
    private func miniStatCard(value: String, label: String, color: Color, bg: Color) -> some View {
        VStack(spacing: 6) {
            Text(value).font(.title2).bold().foregroundColor(color)
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, minHeight: 90)
        .background(bg)
        .cornerRadius(16)
    }
}

#Preview {
    let container: ModelContainer = {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: SkinLog.self, RoutineStep.self, configurations: config)
        
        let baseTime = Date()
        let mockLogs = [
            SkinLog(conditionIndex: 1, noteText: "Dull skin", selectedConcerns: []),
            SkinLog(conditionIndex: 2, noteText: "Normal skin", selectedConcerns: []),
            SkinLog(conditionIndex: 4, noteText: "Glowing treatment", selectedConcerns: [])
        ]
        
        for (index, log) in mockLogs.enumerated() {
            log.date = Calendar.current.date(byAdding: .day, value: index - 2, to: baseTime) ?? baseTime
            container.mainContext.insert(log)
        }
        
        return container
    }()
    
    return InsightsView()
        .modelContainer(container)
}
