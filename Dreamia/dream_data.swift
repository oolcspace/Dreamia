import SwiftUI

// ImageData 结构体：用于封装单张图片的ID和数据
struct ImageData: Identifiable, Codable {
    let id: UUID
    let data: Data
}

// JournalBlock 枚举：定义梦境内容的块类型
enum JournalBlock: Identifiable, Codable {
    case text(id: UUID, content: String)
    case simulatedAudio(id: UUID)
    case imageRow(id: UUID, images: [ImageData]) // 新增：图片行，包含多张图片

    var id: UUID {
        switch self {
        case .text(let id, _): return id
        case .simulatedAudio(let id): return id
        case .imageRow(let id, _): return id
        }
    }
}

// 梦境记录数据模型
struct DreamEntry: Identifiable, Codable {
    let id: UUID
    let entryNumber: Int? // 新增：梦境编号（可选类型，兼容旧数据）
    let date: Date
    var blocks: [JournalBlock] // 存储梦境的块序列
    
    init(id: UUID = UUID(), entryNumber: Int? = nil, date: Date, blocks: [JournalBlock] = []) {
        self.id = id
        self.entryNumber = entryNumber
        self.date = date
        self.blocks = blocks
    }
    
    var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        return formatter.string(from: date)
    }
    
    // 获取第一个文本块的内容，用于摘要显示
    var firstTextContent: String? {
        for block in blocks {
            if case .text(_, let content) = block, !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return content
            }
        }
        return nil
    }
}

// 数据管理器
class DreamManager: ObservableObject {
    @Published var dreams: [DreamEntry] = []
    
    private let userDefaults = UserDefaults.standard
    private let dreamsKey = "SavedDreams"
    private let migrationKey = "DreamEntryNumberMigrated" // 新增：迁移标记
    
    init() {
        loadDreams()
        performOneTimeMigration() // 只执行一次的迁移
    }
    
    func saveDreams() {
        if let encoded = try? JSONEncoder().encode(dreams) {
            userDefaults.set(encoded, forKey: dreamsKey)
        }
    }
    
    func loadDreams() {
        if let savedDreamsData = userDefaults.data(forKey: dreamsKey) {
            if let decodedDreams = try? JSONDecoder().decode([DreamEntry].self, from: savedDreamsData) {
                dreams = decodedDreams.sorted(by: { $0.date > $1.date })
            }
        }
    }
    
    // 新增：只执行一次的迁移逻辑
    private func performOneTimeMigration() {
        // 检查是否已经迁移过
        let hasMigrated = userDefaults.bool(forKey: migrationKey)
        
        if !hasMigrated {
            assignEntryNumbers()
            // 标记为已迁移，下次启动就不会再执行
            userDefaults.set(true, forKey: migrationKey)
        }
    }
    
    // 修改：只在迁移时调用的编号分配方法
    private func assignEntryNumbers() {
        var hasChanges = false
        var nextNumber = 1
        
        // 按日期排序（最老的在前），分配连续编号
        let sortedByDate = dreams.sorted(by: { $0.date < $1.date })
        
        for i in 0..<dreams.count {
            let sortedDream = sortedByDate[i]
            if let index = dreams.firstIndex(where: { $0.id == sortedDream.id }) {
                if dreams[index].entryNumber == nil {
                    dreams[index] = DreamEntry(
                        id: dreams[index].id,
                        entryNumber: nextNumber,
                        date: dreams[index].date,
                        blocks: dreams[index].blocks
                    )
                    hasChanges = true
                }
                nextNumber += 1
            }
        }
        
        // 如果有变化，保存数据
        if hasChanges {
            saveDreams()
        }
    }
    
    // 获取下一个编号 - 优化版本
    private func getNextEntryNumber() -> Int {
        // 如果没有梦境，返回1
        guard !dreams.isEmpty else { return 1 }
        
        // 查找最大编号，如果所有梦境都有编号就直接返回最大值+1
        let maxNumber = dreams.compactMap { $0.entryNumber }.max() ?? 0
        return maxNumber + 1
    }
    
    func addDream(_ dream: DreamEntry) {
        // 为新梦境分配编号
        let dreamWithNumber = DreamEntry(
            id: dream.id,
            entryNumber: getNextEntryNumber(),
            date: dream.date,
            blocks: dream.blocks
        )
        
        dreams.append(dreamWithNumber)
        dreams.sort(by: { $0.date > $1.date })
        saveDreams()
    }
    
    func updateDream(_ dream: DreamEntry) {
        if let index = dreams.firstIndex(where: { $0.id == dream.id }) {
            dreams[index] = dream
            dreams.sort(by: { $0.date > $1.date })
            saveDreams()
        }
    }
    
    func deleteDream(at offsets: IndexSet) {
        dreams.remove(atOffsets: offsets)
        saveDreams()
    }
    
    func getDreamForToday() -> DreamEntry? {
        let calendar = Calendar.current
        return dreams.first(where: { calendar.isDateInToday($0.date) })
    }
    
    func getLatestDream() -> DreamEntry? {
        return dreams.first // dreams已经按日期排序，第一个就是最新的
    }
}
