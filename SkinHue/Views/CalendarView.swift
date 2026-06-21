import SwiftUI
import SwiftData

struct CalendarView: View {
    @Query(sort: \SkinLog.date, order: .reverse) private var allLogs: [SkinLog]
    @Query private var allSteps: [RoutineStep]
    
    @State private var isShowingSkinLog = false
    
    let daysOfWeek = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
    
    //Mengambil tanggal hari ini secara real-time
    private var currentDate: Date { Date() }
    
    //Mendapatkan angka tanggal hari ini
    private var currentDayNumber: Int {
        Calendar.current.component(.day, from: currentDate)
    }
    
    //Membuat teks Header otomatis
    private var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: currentDate)
    }
    
    //Menghitung jumlah hari pada bulan berjalan secara otomatis (bisa 28, 29, 30, atau 31 hari)
    private var daysInCurrentMonth: [Int] {
        let calendar = Calendar.current
        if let range = calendar.range(of: .day, in: .month, for: currentDate) {
            return Array(range)
        }
        return Array(1...30)
    }
    
    //Menghitung jumlah slot kosong di awal minggu agar tanggal 1 jatuh di hari yang tepat
    private var emptySlotsCount: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: currentDate)
        if let firstDayOfMonth = calendar.date(from: components) {
            let weekday = calendar.component(.weekday, from: firstDayOfMonth)
            return weekday - 1 // 0 untuk Minggu, 1 untuk Senin, dst.
        }
        return 0
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 16) {
                        
                        Text("Calendar")
                            .font(.title).bold()
                            .foregroundColor(.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 16)
                        
                        // Main Calendar Card
                        VStack(spacing: 16) {
                            HStack {
                                // Menampilkan nama bulan dan tahun secara dinamis
                                Text(monthYearString)
                                    .font(.body).bold()
                                    .foregroundColor(.textPrimary)
                                Spacer()
                                HStack(spacing: 16) {
                                    Image(systemName: "chevron.left")
                                    Image(systemName: "chevron.right")
                                }
                                .font(.footnote)
                                .foregroundColor(.themePrimary)
                            }
                            
                            HStack(spacing: 0) {
                                ForEach(daysOfWeek, id: \.self) { day in
                                    Text(day)
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(.textSecondary)
                                        .frame(maxWidth: .infinity)
                                }
                            }
                            
                            let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
                            LazyVGrid(columns: columns, spacing: 12) {
                                // Menghasilkan slot kosong di awal baris kalender secara dinamis
                                ForEach(0..<emptySlotsCount, id: \.self) { _ in
                                    Text("")
                                }
                                
                                // Menampilkan daftar angka tanggal sesuai jumlah hari di bulan ini
                                ForEach(daysInCurrentMonth, id: \.self) { day in
                                    VStack(spacing: 4) {
                                        Text("\(day)")
                                            .font(.footnote)
                                            .foregroundColor(day == currentDayNumber ? .white : .textPrimary)
                                            .bold(day == currentDayNumber)
                                            .frame(width: 28, height: 28)
                                            .background(day == currentDayNumber ? Color.themePrimary : Color.clear)
                                            .clipShape(Circle())
                                        
                                        Circle()
                                            .fill(getIndicatorColor(for: day))
                                            .frame(width: 4, height: 4)
                                    }
                                }
                            }
                            
                            Divider()
                            
                            HStack(spacing: 16) {
                                statusLegend(color: .statusSuccess, title: "Logged")
                                statusLegend(color: .textSecondary.opacity(0.3), title: "No Log")
                            }
                        }
                        .padding(16)
                        .background(Color.white)
                        .cornerRadius(24)
                        .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 6)
                        
                        // Today Actions Container Card (Hanya Skin Log)
                        VStack(alignment: .leading, spacing: 0) {
                            Text("Today")
                                .font(.body).bold()
                                .foregroundColor(.textPrimary)
                                .padding([.top, .horizontal], 16)
                                .padding(.bottom, 8)
                            
                            Button(action: { isShowingSkinLog = true }) {
                                calendarRow(icon: "📓", title: "Skin Log", subtitle: "How is your skin today?")
                            }
                            .padding(.bottom, 6)
                        }
                        .background(Color.white)
                        .cornerRadius(24)
                        .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 6)
                        
                        Color.clear.frame(height: 80)
                    }
                    .padding(.horizontal, 16)
                }
            }
            .fullScreenCover(isPresented: $isShowingSkinLog) {
                SkinLogView()
            }
        }
    }
    
    // Fungsi memeriksa log secara akurat mencocokkan Tanggal, Bulan, dan Tahun
    private func getIndicatorColor(for day: Int) -> Color {
        let calendar = Calendar.current
        let currentComponents = calendar.dateComponents([.year, .month], from: currentDate)
        
        let hasLog = allLogs.contains { log in
            let logComponents = calendar.dateComponents([.year, .month, .day], from: log.date)
            return logComponents.day == day &&
                   logComponents.month == currentComponents.month &&
                   logComponents.year == currentComponents.year
        }
        return hasLog ? .statusSuccess : Color.clear
    }
    
    private func statusLegend(color: Color, title: String) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 6, height: 6)
            Text(title).font(.footnote).foregroundColor(.textSecondary)
        }
    }
    
    private func calendarRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(spacing: 14) {
            Text(icon)
                .font(.title2)
                .frame(width: 44, height: 44)
                .background(Color.themeBackground.opacity(0.3))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body.weight(.semibold))
                    .foregroundColor(.textPrimary)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
            }
            .multilineTextAlignment(.leading)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.subheadline)
                .foregroundColor(.textSecondary.opacity(0.5))
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
    }
}

#Preview {
    let container: ModelContainer = {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: SkinLog.self, RoutineStep.self, configurations: config)
        let sampleLog = SkinLog(
            conditionIndex: 3, // 3 = Good
            noteText: "Kulit membaik hari ini",
            selectedConcerns: ["Redness"],
            imageData: nil
        )
        container.mainContext.insert(sampleLog)
        
        return container
    }()
    
    CalendarView()
        .modelContainer(container)
}
