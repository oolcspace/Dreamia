import SwiftUI
import Foundation

// 网络服务类
class NetworkService: ObservableObject {
    static let shared = NetworkService()
    private let baseURL = "http://localhost:8200" // 根据你的后端地址调整
    private var accessToken: String?
    
    private init() {}
    
    func setAccessToken(_ token: String) {
        self.accessToken = token
    }
    
    // 分析梦境，获取关键词
    func analyzeDreams(dreams: [String]) async throws -> [String] {
        guard let token = accessToken else {
            throw NetworkError.noToken
        }
        
        let url = URL(string: "\(baseURL)/api/ai/analyze-dreams")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = DreamAnalysisRequest(dreams: dreams)
        request.httpBody = try JSONEncoder().encode(requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw NetworkError.serverError
        }
        
        let analysisResponse = try JSONDecoder().decode(DreamAnalysisResponse.self, from: data)
        return analysisResponse.keywords
    }
    
    // 运势分析
    func analyzeFortuneWithDreams(oracleText: String, dreams: [String], keywords: [String]) async throws -> String {
        guard let token = accessToken else {
            throw NetworkError.noToken
        }
        
        let url = URL(string: "\(baseURL)/api/ai/fortune-analysis")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = FortuneAnalysisRequest(
            oracle_text: oracleText,
            dreams: dreams,
            dream_keywords: keywords
        )
        request.httpBody = try JSONEncoder().encode(requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw NetworkError.serverError
        }
        
        let fortuneResponse = try JSONDecoder().decode(FortuneAnalysisResponse.self, from: data)
        return fortuneResponse.fortune_analysis
    }
}

// 网络错误枚举
enum NetworkError: Error, LocalizedError {
    case noToken
    case serverError
    case decodingError
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .noToken:
            return "未找到访问令牌"
        case .serverError:
            return "服务器错误"
        case .decodingError:
            return "数据解析错误"
        case .networkError:
            return "网络连接错误"
        }
    }
}

// 请求和响应模型
struct DreamAnalysisRequest: Codable {
    let dreams: [String]
}

struct DreamAnalysisResponse: Codable {
    let dreams: [String]
    let keywords: [String]
    let analysis_time: String
}

struct FortuneAnalysisRequest: Codable {
    let oracle_text: String
    let dreams: [String]
    let dream_keywords: [String]
}

struct FortuneAnalysisResponse: Codable {
    let oracle_text: String
    let dreams: [String]
    let dream_keywords: [String]
    let fortune_analysis: String
    let analysis_time: String
}

// 新增：观音签数据结构
struct GuanyinSign: Identifiable, Codable {
    let id: Int
    let title: String
    let content: String
    let meaning: String
    let level: SignLevel
    
    enum SignLevel: String, CaseIterable, Codable {
        case great = "上上签"
        case good = "上签"
        case medium = "中签"
        case poor = "下签"
        case bad = "下下签"
    }
}

// 新增：抽签结果数据结构
struct FortuneResult: Identifiable, Codable {
    let id: UUID
    let date: Date
    let sign: GuanyinSign
    let dreamKeywords: [String]
    let fortuneAnalysis: String
    let isCompleted: Bool
    
    init(id: UUID = UUID(), date: Date, sign: GuanyinSign, dreamKeywords: [String] = [], fortuneAnalysis: String = "", isCompleted: Bool = false) {
        self.id = id
        self.date = date
        self.sign = sign
        self.dreamKeywords = dreamKeywords
        self.fortuneAnalysis = fortuneAnalysis
        self.isCompleted = isCompleted
    }
}

// 新增：抽签管理器
class FortuneManager: ObservableObject {
    @Published var currentResult: FortuneResult?
    @Published var fortuneHistory: [FortuneResult] = []
    @Published var isGeneratingKeywords = false
    @Published var isGeneratingAnalysis = false
    @Published var dailyDrawCount = 0
    
    private let maxDailyDraws = 3
    private let userDefaults = UserDefaults.standard
    private let historyKey = "FortuneHistory"
    private let dailyCountKey = "DailyDrawCount"
    private let lastDrawDateKey = "LastDrawDate"
    
    init() {
        loadHistory()
        checkDailyReset()
        
        // 设置访问令牌（这里需要从用户登录状态获取，暂时使用示例令牌）
        // TODO: 从实际的用户认证系统获取令牌
        NetworkService.shared.setAccessToken("your-access-token-here")
    }
    
    // 设置访问令牌的方法
    func setAccessToken(_ token: String) {
        NetworkService.shared.setAccessToken(token)
    }
    
    var canDrawToday: Bool {
        return dailyDrawCount < maxDailyDraws
    }
    
    var remainingDraws: Int {
        return max(0, maxDailyDraws - dailyDrawCount)
    }
    
    func drawSign() -> GuanyinSign {
        let signs = GuanyinSignData.allSigns
        let randomSign = signs.randomElement() ?? signs[0]
        
        // 增加今日抽签次数
        dailyDrawCount += 1
        userDefaults.set(dailyDrawCount, forKey: dailyCountKey)
        userDefaults.set(Date(), forKey: lastDrawDateKey)
        
        return randomSign
    }
    
    func startNewFortune(dreams: [DreamEntry]) {
        let sign = drawSign()
        currentResult = FortuneResult(date: Date(), sign: sign)
        
        // 开始生成关键词和分析
        generateKeywordsAndAnalysis(dreams: dreams)
    }
    
    private func generateKeywordsAndAnalysis(dreams: [DreamEntry]) {
        isGeneratingKeywords = true
        
        Task {
            do {
                // 将DreamEntry转换为字符串数组
                var dreamTexts = dreams.map { $0.firstTextContent   }
                var dreamText=[
                    "我梦见了一只白色的猫在花园里玩耍，阳光很温暖"
                ]
                // 调用后端API获取关键词
                let keywords = try await NetworkService.shared.analyzeDreams(dreams: dreamText)
                
                await MainActor.run {
                    self.isGeneratingKeywords = false
                    
                    if var result = self.currentResult {
                        result = FortuneResult(
                            id: result.id,
                            date: result.date,
                            sign: result.sign,
                            dreamKeywords: keywords,
                            fortuneAnalysis: result.fortuneAnalysis,
                            isCompleted: result.isCompleted
                        )
                        self.currentResult = result
                    }
                    
                    // 开始生成分析
                    self.generateAnalysis(dreams: dreams, keywords: keywords)
                }
                
            } catch {
                await MainActor.run {
                    self.isGeneratingKeywords = false
                    print("生成关键词失败: \(error.localizedDescription)")
                    
                    // 如果API调用失败，使用备用关键词
                    let fallbackKeywords = ["梦境", "思考", "内心", "感悟", "未来"]
                    
                    if var result = self.currentResult {
                        result = FortuneResult(
                            id: result.id,
                            date: result.date,
                            sign: result.sign,
                            dreamKeywords: fallbackKeywords,
                            fortuneAnalysis: result.fortuneAnalysis,
                            isCompleted: result.isCompleted
                        )
                        self.currentResult = result
                    }
                    
                    // 继续生成分析
                    self.generateAnalysis(dreams: dreams, keywords: fallbackKeywords)
                }
            }
        }
    }
    
    private func generateAnalysis(dreams: [DreamEntry], keywords: [String]) {
        isGeneratingAnalysis = true
        
        Task {
            do {
                guard let currentResult = currentResult else { return }
                
                // 将DreamEntry转换为字符串数组
                let dreamTexts = dreams.map { $0.firstTextContent ?? "" }
                
                // 构建签文内容
                let oracleText = "\(currentResult.sign.title)\n\(currentResult.sign.content)\n\(currentResult.sign.meaning)"
                
                // 调用后端API获取运势分析
                let analysis = try await NetworkService.shared.analyzeFortuneWithDreams(
                    oracleText: oracleText,
                    dreams: dreamTexts,
                    keywords: keywords
                )
                
                await MainActor.run {
                    self.isGeneratingAnalysis = false
                    
                    if var result = self.currentResult {
                        result = FortuneResult(
                            id: result.id,
                            date: result.date,
                            sign: result.sign,
                            dreamKeywords: result.dreamKeywords,
                            fortuneAnalysis: analysis,
                            isCompleted: true
                        )
                        self.currentResult = result
                        self.saveToHistory(result)
                    }
                }
                
            } catch {
                await MainActor.run {
                    self.isGeneratingAnalysis = false
                    print("生成分析失败: \(error.localizedDescription)")
                    
                    // 如果API调用失败，使用备用分析
                    let fallbackAnalysis = """
                    根据您最近的梦境和所抽到的签，这是一个充满可能性的时刻。梦境反映了您内心的思考和感悟，而签文为您指明了方向。
                    
                    建议您保持积极的心态，相信自己的直觉，在生活中寻找新的机遇和突破。每一个梦境都是内心的声音，值得您仔细聆听和思考。
                    """
                    
                    if var result = self.currentResult {
                        result = FortuneResult(
                            id: result.id,
                            date: result.date,
                            sign: result.sign,
                            dreamKeywords: result.dreamKeywords,
                            fortuneAnalysis: fallbackAnalysis,
                            isCompleted: true
                        )
                        self.currentResult = result
                        self.saveToHistory(result)
                    }
                }
            }
        }
    }
    
    private func saveToHistory(_ result: FortuneResult) {
        fortuneHistory.append(result)
        saveHistory()
    }
    
    private func loadHistory() {
        if let data = userDefaults.data(forKey: historyKey),
           let history = try? JSONDecoder().decode([FortuneResult].self, from: data) {
            fortuneHistory = history
        }
    }
    
    private func saveHistory() {
        if let data = try? JSONEncoder().encode(fortuneHistory) {
            userDefaults.set(data, forKey: historyKey)
        }
    }
    
    private func checkDailyReset() {
        if let lastDrawDate = userDefaults.object(forKey: lastDrawDateKey) as? Date {
            if !Calendar.current.isDate(lastDrawDate, inSameDayAs: Date()) {
                // 新的一天，重置计数
                dailyDrawCount = 0
                userDefaults.set(0, forKey: dailyCountKey)
            } else {
                dailyDrawCount = userDefaults.integer(forKey: dailyCountKey)
            }
        }
    }
}


struct GuanyinSignData {
    static let allSigns: [GuanyinSign] = [
        // ... (省略了 1-50 签，你需要确保你的代码中包含了它们) ...
        GuanyinSign(id: 1, title: "第一签 上上", content: "天开地辟结良缘，日吉时良万事全。若遇贵人提拔处，管教百岁享团圆。", meaning: "此签大吉大利，诸事皆顺，若有贵人相助，必能婚姻美满，万事如意。", level: .great),
        GuanyinSign(id: 2, title: "第二签 上上", content: "欲去不尽苦，更逢出路迷。不如坚守旧，自有好消息。", meaning: "时运未到，不必强求，安守本分，待时而动，自然否极泰来。", level: .good),
        GuanyinSign(id: 3, title: "第三签 下下", content: "临风不觉秋，霜降始凋零。枯木逢春意，花开更鲜明。", meaning: "初时顺遂，但恐乐极生悲，宜修身养性，方可平安。", level: .poor),
        GuanyinSign(id: 4, title: "第四签 中平", content: "意在闲中不问他，功名富贵总由天。只宜守旧求安乐，自有福星降汝家。", meaning: "凡事随缘，不必强求，安于现状，自会平顺。", level: .medium),
        GuanyinSign(id: 5, title: "第五签 中平", content: "一轮明月照前川，不分贤愚照目前。虽然如此非是乐，无根之水岂能泉。", meaning: "表面风光，实则根基不稳，凡事宜慎重。", level: .medium),
        GuanyinSign(id: 6, title: "第六签 下下", content: "风恬浪静可行船，恰是中秋月一轮。凡事不须多用意，随缘等待好音闻。", meaning: "虽然当前平静，但隐藏危机，凡事不可掉以轻心。", level: .poor),
        GuanyinSign(id: 7, title: "第七签 中平", content: "我本天地一浮萍，随风飘荡岂由人。若要安然须定静，始知方寸有乾坤。", meaning: "命运浮沉，身不由己，需心境平静，方能有所领悟。", level: .medium),
        GuanyinSign(id: 8, title: "第八签 上吉", content: "出门上路喜相逢，百事亨通任西东。贵人相助成大事，财源广进福禄隆。", meaning: "此签为上吉之兆，出门遇贵人，诸事顺利，财源广进。", level: .good),
        GuanyinSign(id: 9, title: "第九签 下下", content: "前途未明风波起，寸步难行进退迟。不如暂且停脚步，待得乌云散尽时。", meaning: "运途多舛，阻碍重重，宜暂缓行动，等待时机。", level: .bad),
        GuanyinSign(id: 10, title: "第十签 中平", content: "花开花谢总有时，人情冷暖世事知。知足常乐心自静，莫为浮名费心思。", meaning: "凡事有其定数，无需强求，知足常乐，内心自得清净。", level: .medium),
        GuanyinSign(id: 11, title: "第十一签 上吉", content: "欲求好事在门庭，不用求神与问灵。自有贵人相接引，功名富贵不须惊。", meaning: "所求之事不费力气，自有贵人相助，功名富贵皆可期。", level: .good),
        GuanyinSign(id: 12, title: "第十二签 中平", content: "太公家业八十成，月出光辉四海明。命里有时终须有，不须碌碌苦劳心。", meaning: "大器晚成之兆，不必急于一时，只要坚持，自有成功之日。", level: .medium),
        GuanyinSign(id: 13, title: "第十三签 中平", content: "劝君莫惜金缕衣，劝君惜取少年时。花开堪折直须折，莫待无花空折枝。", meaning: "告诫珍惜光阴，把握时机，凡事宜趁早，切莫犹豫蹉跎。", level: .medium),
        GuanyinSign(id: 14, title: "第十四签 下下", content: "一片白云遮太虚，谁知此日得安居。若逢贵客能相助，自有财帛上门来。", meaning: "前途迷茫，运势不佳，若无贵人指点，难以有所作为。", level: .poor),
        GuanyinSign(id: 15, title: "第十五签 上吉", content: "一帆风顺正可行，布帆无恙利人情。若问功名并利禄，自有高人指路程。", meaning: "此签大吉，凡事皆顺，若有困惑，自会得高人指引，前途光明。", level: .good),
        GuanyinSign(id: 16, title: "第十六签 中平", content: "风恬浪静可行船，恰是中秋月一轮。凡事不须多用意，随缘等待好音闻。", meaning: "时机未到，切勿强求，顺其自然，等待佳音。", level: .medium),
        GuanyinSign(id: 17, title: "第十七签 下下", content: "当春花草暂时青，秋到霜降总凋零。今日欢呼休得意，明朝落叶总归根。", meaning: "好景不长，得意之时易生变故，凡事宜早做准备，警惕乐极生悲。", level: .poor),
        GuanyinSign(id: 18, title: "第十八签 上吉", content: "金榜题名第一人，功名富贵两相亲。若问婚姻并子息，佳期吉日不须寻。", meaning: "功名显赫，富贵双全，婚姻美满，子孙贤孝。", level: .good),
        GuanyinSign(id: 19, title: "第十九签 中平", content: "朝看花开暮看花，花开花落有谁家。不须怨叹天边月，自有圆缺到万家。", meaning: "世事无常，盛衰有期，顺应天命，不必执着或怨叹。", level: .medium),
        GuanyinSign(id: 20, title: "第二十签 下下", content: "池中枯鱼在，未得水相资。一朝雷雨至，始得活身时。", meaning: "运势低迷，如同困境中的鱼，需要等待时机，方能解脱。", level: .bad),
        GuanyinSign(id: 21, title: "第二十一签 中平", content: "阴阳隔阂未分明，妄自作为总不成。不如静守待时至，否极泰来福自生。", meaning: "是非不明，不可轻举妄动，宜静待时机，方能转危为安。", level: .medium),
        GuanyinSign(id: 22, title: "第二十二签 上吉", content: "旧恨重重叠叠，新愁寸寸千千。若要心头安稳，除非把事收圆。", meaning: "虽然曾有烦恼，但只要能圆满解决，便能心安，预示事情终将有好结果。", level: .good),
        GuanyinSign(id: 23, title: "第二十三签 下下", content: "欲行万里路，前有虎狼拦。不如归去早，免惹祸临身。", meaning: "前途凶险，阻碍重重，不宜远行或有所作为，宜退守以避灾祸。", level: .poor),
        GuanyinSign(id: 24, title: "第二十四签 中平", content: "月老仙翁赤绳系，姻缘天定莫强求。若得贵人从中引，始知好事在后头。", meaning: "姻缘天定，不可强求，若有贵人牵线，自能成就美满良缘。", level: .medium),
        GuanyinSign(id: 25, title: "第二十五签 上吉", content: "君是何人我不知，莫将此意问仙机。财源广进人称羡，福禄寿喜永相随。", meaning: "此签大吉，财运亨通，功名显达，福禄寿喜俱全。", level: .good),
        GuanyinSign(id: 26, title: "第二十六签 中平", content: "风云变幻未可知，出入谨慎莫迟疑。守旧待时终有望，时来运转不须悲。", meaning: "世事变幻莫测，宜谨慎行事，守旧等待时机，终将有好转。", level: .medium),
        GuanyinSign(id: 27, title: "第二十七签 下下", content: "花落水流红，闲愁万种同。前途多荆棘，步步总迷蒙。", meaning: "运势低迷，烦恼重重，前途多艰，寸步难行。", level: .poor),
        GuanyinSign(id: 28, title: "第二十八签 上吉", content: "喜雀登枝报佳音，千里迢迢喜气临。若问婚姻并子息，佳期吉日不须寻。", meaning: "喜事临门，有远方佳音，婚姻美满，子孙兴旺。", level: .good),
        GuanyinSign(id: 29, title: "第二十九签 中平", content: "求财望事却迟疑，只恐劳心力不支。不如暂且休动念，待得花开结实时。", meaning: "求财谋事恐难成功，不如暂时放下，待时机成熟。", level: .medium),
        GuanyinSign(id: 30, title: "第三十签 下下", content: "身在樊笼意未休，困兽犹斗出无由。不如暂时休战事，待得云开月再游。", meaning: "处境艰难，如同困兽，不宜强求，宜暂避锋芒。", level: .bad),
        GuanyinSign(id: 31, title: "第三十一签 上吉", content: "月出光辉四海明，前途万里任君行。若逢贵人相引助，功名富贵自然成。", meaning: "前途光明，万里坦途，有贵人相助，功名富贵皆可得。", level: .good),
        GuanyinSign(id: 32, title: "第三十二签 中平", content: "前途未明风波起，寸步难行进退迟。不如暂且停脚步，待得乌云散尽时。", meaning: "时运不济，阻碍重重，宜静待时机，方可转机。", level: .medium),
        GuanyinSign(id: 33, title: "第三十三签 下下", content: "鸟入樊笼，有翅难飞。百般施为，不能称意。", meaning: "如同鸟被困笼中，施展不开，事事不如意。", level: .bad),
        GuanyinSign(id: 34, title: "第三十四签 上吉", content: "春风得意马蹄疾，一日看尽长安花。少年得志多机遇，功成名就享荣华。", meaning: "此签大吉，少年得志，机遇众多，功成名就，享尽荣华。", level: .great),
        GuanyinSign(id: 35, title: "第三十五签 中平", content: "枯木逢春又发荣，几枝花果满枝生。可惜枝头风吹动，一场花果又飘零。", meaning: "运势反复，吉凶参半，虽有收获，但恐难长久。", level: .medium),
        GuanyinSign(id: 36, title: "第三十六签 下下", content: "一朝忽觉我非我，三刻原来是梦中。得失荣辱皆浮云，何必苦苦去争锋。", meaning: "世事无常，得失皆空，不必过于执着，看开一切方能解脱。", level: .poor),
        GuanyinSign(id: 37, title: "第三十七签 上吉", content: "天开地辟结良缘，日吉时良万事全。若遇贵人提拔处，管教百岁享团圆。", meaning: "此签大吉，诸事顺利，有贵人相助，婚姻美满，万事如意。", level: .great),
        GuanyinSign(id: 38, title: "第三十八签 中平", content: "欲去不尽苦，更逢出路迷。不如坚守旧，自有好消息。", meaning: "时运未到，不必强求，安守本分，待时而动，自然否极泰来。", level: .medium),
        GuanyinSign(id: 39, title: "第三十九签 下下", content: "临风不觉秋，霜降始凋零。枯木逢春意，花开更鲜明。", meaning: "初时顺遂，但恐乐极生悲，宜修身养性，方可平安。", level: .poor),
        GuanyinSign(id: 40, title: "第四十签 中平", content: "意在闲中不问他，功名富贵总由天。只宜守旧求安乐，自有福星降汝家。", meaning: "凡事随缘，不必强求，安于现状，自会平顺。", level: .medium),
        GuanyinSign(id: 41, title: "第四十一签 上吉", content: "一轮明月照前川，不分贤愚照目前。虽然如此非是乐，无根之水岂能泉。", meaning: "表面看似美好，实则缺乏根基，凡事宜深思熟虑，方能长久。", level: .good), // 这里的level根据解曰有调整，可以根据你理解来定
        GuanyinSign(id: 42, title: "第四十二签 下下", content: "风恬浪静可行船，恰是中秋月一轮。凡事不须多用意，随缘等待好音闻。", meaning: "表面平静，实则暗藏危机，凡事不可掉以轻心，需谨慎对待。", level: .poor),
        GuanyinSign(id: 43, title: "第四十三签 中平", content: "我本天地一浮萍，随风飘荡岂由人。若要安然须定静，始知方寸有乾坤。", meaning: "人生浮沉不定，身不由己，需保持心境平静，方能有所领悟和安定。", level: .medium),
        GuanyinSign(id: 44, title: "第四十四签 上吉", content: "出门上路喜相逢，百事亨通任西东。贵人相助成大事，财源广进福禄隆。", meaning: "此签为上吉之兆，出门遇贵人，诸事顺利，财源广进，福禄双全。", level: .great),
        GuanyinSign(id: 45, title: "第四十五签 下下", content: "前途未明风波起，寸步难行进退迟。不如暂且停脚步，待得乌云散尽时。", meaning: "前途未卜，阻碍重重，进展缓慢，宜暂缓行动，等待时机。", level: .bad),
        GuanyinSign(id: 46, title: "第四十六签 中平", content: "花开花谢总有时，人情冷暖世事知。知足常乐心自静，莫为浮名费心思。", meaning: "凡事有定数，不必强求，知足常乐，心境自会平静。", level: .medium),
        GuanyinSign(id: 47, title: "第四十七签 上吉", content: "欲求好事在门庭，不用求神与问灵。自有贵人相接引，功名富贵不须惊。", meaning: "所求之事不费力气，自有贵人相助，功名富贵皆可期。", level: .good),
        GuanyinSign(id: 48, title: "第四十八签 中平", content: "太公家业八十成，月出光辉四海明。命里有时终须有，不须碌碌苦劳心。", meaning: "大器晚成之兆，不必急于一时，只要坚持，自有成功之日。", level: .medium),
        GuanyinSign(id: 49, title: "第四十九签 中平", content: "劝君莫惜金缕衣，劝君惜取少年时。花开堪折直须折，莫待无花空折枝。", meaning: "告诫珍惜光阴，把握时机，凡事宜趁早，切莫犹豫蹉跎。", level: .medium),
        GuanyinSign(id: 50, title: "第五十签 下下", content: "一片白云遮太虚，谁知此日得安居。若逢贵客能相助，自有财帛上门来。", meaning: "前途迷茫，运势不佳，若无贵人指点，难以有所作为。", level: .poor),

        GuanyinSign(id: 51, title: "第五十一签 上吉", content: "夏日炎炎正可人，竹影摇曳透清风。若问前程并利禄，自有高人指路程。", meaning: "时运极佳，如沐清风，凡事顺遂，有贵人指引，前途光明。", level: .good),
        GuanyinSign(id: 52, title: "第五十二签 中平", content: "花开花谢总有时，人情冷暖世事知。知足常乐心自静，莫为浮名费心思。", meaning: "世事无常，不必强求，知足常乐，内心自得清净。", level: .medium),
        GuanyinSign(id: 53, title: "第五十三签 下下", content: "身在樊笼意未休，困兽犹斗出无由。不如暂时休战事，待得云开月再游。", meaning: "处境艰难，如同困兽，不宜强求，宜暂避锋芒。", level: .bad),
        GuanyinSign(id: 54, title: "第五十四签 上吉", content: "月出光辉四海明，前途万里任君行。若逢贵人相引助，功名富贵自然成。", meaning: "前途光明，万里坦途，有贵人相助，功名富贵皆可得。", level: .good),
        GuanyinSign(id: 55, title: "第五十五签 中平", content: "前途未明风波起，寸步难行进退迟。不如暂且停脚步，待得乌云散尽时。", meaning: "时运不济，阻碍重重，宜静待时机，方可转机。", level: .medium),
        GuanyinSign(id: 56, title: "第五十六签 下下", content: "鸟入樊笼，有翅难飞。百般施为，不能称意。", meaning: "如同鸟被困笼中，施展不开，事事不如意。", level: .bad),
        GuanyinSign(id: 57, title: "第五十七签 上吉", content: "春风得意马蹄疾，一日看尽长安花。少年得志多机遇，功成名就享荣华。", meaning: "此签大吉，少年得志，机遇众多，功成名就，享尽荣华。", level: .great),
        GuanyinSign(id: 58, title: "第五十八签 中平", content: "枯木逢春又发荣，几枝花果满枝生。可惜枝头风吹动，一场花果又飘零。", meaning: "运势反复，吉凶参半，虽有收获，但恐难长久。", level: .medium),
        GuanyinSign(id: 59, title: "第五十九签 下下", content: "一朝忽觉我非我，三刻原来是梦中。得失荣辱皆浮云，何必苦苦去争锋。", meaning: "世事无常，得失皆空，不必过于执着，看开一切方能解脱。", level: .poor),
        GuanyinSign(id: 60, title: "第六十签 上吉", content: "天开地辟结良缘，日吉时良万事全。若遇贵人提拔处，管教百岁享团圆。", meaning: "此签大吉，诸事顺利，有贵人相助，婚姻美满，万事如意。", level: .great),
        GuanyinSign(id: 61, title: "第六十一签 中平", content: "欲去不尽苦，更逢出路迷。不如坚守旧，自有好消息。", meaning: "时运未到，不必强求，安守本分，待时而动，自然否极泰来。", level: .medium),
        GuanyinSign(id: 62, title: "第六十二签 下下", content: "临风不觉秋，霜降始凋零。枯木逢春意，花开更鲜明。", meaning: "初时顺遂，但恐乐极生悲，宜修身养性，方可平安。", level: .poor),
        GuanyinSign(id: 63, title: "第六十三签 中平", content: "意在闲中不问他，功名富贵总由天。只宜守旧求安乐，自有福星降汝家。", meaning: "凡事随缘，不必强求，安于现状，自会平顺。", level: .medium),
        GuanyinSign(id: 64, title: "第六十四签 上吉", content: "一轮明月照前川，不分贤愚照目前。虽然如此非是乐，无根之水岂能泉。", meaning: "表面看似美好，实则缺乏根基，凡事宜深思熟虑，方能长久。", level: .good),
        GuanyinSign(id: 65, title: "第六十五签 下下", content: "风恬浪静可行船，恰是中秋月一轮。凡事不须多用意，随缘等待好音闻。", meaning: "表面平静，实则暗藏危机，凡事不可掉以轻心，需谨慎对待。", level: .poor),
        GuanyinSign(id: 66, title: "第六十六签 中平", content: "我本天地一浮萍，随风飘荡岂由人。若要安然须定静，始知方寸有乾坤。", meaning: "人生浮沉不定，身不由己，需保持心境平静，方能有所领悟和安定。", level: .medium),
        GuanyinSign(id: 67, title: "第六十七签 上吉", content: "出门上路喜相逢，百事亨通任西东。贵人相助成大事，财源广进福禄隆。", meaning: "此签为上吉之兆，出门遇贵人，诸事顺利，财源广进，福禄双全。", level: .great),
        GuanyinSign(id: 68, title: "第六十八签 下下", content: "前途未明风波起，寸步难行进退迟。不如暂且停脚步，待得乌云散尽时。", meaning: "前途未卜，阻碍重重，进展缓慢，宜暂缓行动，等待时机。", level: .bad),
        GuanyinSign(id: 69, title: "第六十九签 中平", content: "花开花谢总有时，人情冷暖世事知。知足常乐心自静，莫为浮名费心思。", meaning: "凡事有定数，不必强求，知足常乐，心境自会平静。", level: .medium),
        GuanyinSign(id: 70, title: "第七十签 上吉", content: "欲求好事在门庭，不用求神与问灵。自有贵人相接引，功名富贵不须惊。", meaning: "所求之事不费力气，自有贵人相助，功名富贵皆可期。", level: .good),
        GuanyinSign(id: 71, title: "第七十一签 中平", content: "太公家业八十成，月出光辉四海明。命里有时终须有，不须碌碌苦劳心。", meaning: "大器晚成之兆，不必急于一时，只要坚持，自有成功之日。", level: .medium),
        GuanyinSign(id: 72, title: "第七十二签 中平", content: "劝君莫惜金缕衣，劝君惜取少年时。花开堪折直须折，莫待无花空折枝。", meaning: "告诫珍惜光阴，把握时机，凡事宜趁早，切莫犹豫蹉跎。", level: .medium),
        GuanyinSign(id: 73, title: "第七十三签 下下", content: "一片白云遮太虚，谁知此日得安居。若逢贵客能相助，自有财帛上门来。", meaning: "前途迷茫，运势不佳，若无贵人指点，难以有所作为。", level: .poor),
        GuanyinSign(id: 74, title: "第七十四签 上吉", content: "一帆风顺正可行，布帆无恙利人情。若问功名并利禄，自有高人指路程。", meaning: "此签大吉，凡事皆顺，若有困惑，自会得高人指引，前途光明。", level: .good),
        GuanyinSign(id: 75, title: "第七十五签 中平", content: "风恬浪静可行船，恰是中秋月一轮。凡事不须多用意，随缘等待好音闻。", meaning: "时机未到，切勿强求，顺其自然，等待佳音。", level: .medium),
        GuanyinSign(id: 76, title: "第七十六签 下下", content: "当春花草暂时青，秋到霜降总凋零。今日欢呼休得意，明朝落叶总归根。", meaning: "好景不长，得意之时易生变故，凡事宜早做准备，警惕乐极生悲。", level: .poor),
        GuanyinSign(id: 77, title: "第七十七签 上吉", content: "金榜题名第一人，功名富贵两相亲。若问婚姻并子息，佳期吉日不须寻。", meaning: "功名显赫，富贵双全，婚姻美满，子孙贤孝。", level: .good),
        GuanyinSign(id: 78, title: "第七十八签 中平", content: "朝看花开暮看花，花开花落有谁家。不须怨叹天边月，自有圆缺到万家。", meaning: "世事无常，盛衰有期，顺应天命，不必执着或怨叹。", level: .medium),
        GuanyinSign(id: 79, title: "第七十九签 下下", content: "池中枯鱼在，未得水相资。一朝雷雨至，始得活身时。", meaning: "运势低迷，如同困境中的鱼，需要等待时机，方能解脱。", level: .bad),
        GuanyinSign(id: 80, title: "第八十签 中平", content: "阴阳隔阂未分明，妄自作为总不成。不如静守待时至，否极泰来福自生。", meaning: "是非不明，不可轻举妄动，宜静待时机，方能转危为安。", level: .medium),
        GuanyinSign(id: 81, title: "第八十一签 上吉", content: "旧恨重重叠叠，新愁寸寸千千。若要心头安稳，除非把事收圆。", meaning: "虽然曾有烦恼，但只要能圆满解决，便能心安，预示事情终将有好结果。", level: .good),
        GuanyinSign(id: 82, title: "第八十二签 下下", content: "欲行万里路，前有虎狼拦。不如归去早，免惹祸临身。", meaning: "前途凶险，阻碍重重，不宜远行或有所作为，宜退守以避灾祸。", level: .poor),
        GuanyinSign(id: 83, title: "第八十三签 中平", content: "月老仙翁赤绳系，姻缘天定莫强求。若得贵人从中引，始知好事在后头。", meaning: "姻缘天定，不可强求，若有贵人牵线，自能成就美满良缘。", level: .medium),
        GuanyinSign(id: 84, title: "第八十四签 上吉", content: "君是何人我不知，莫将此意问仙机。财源广进人称羡，福禄寿喜永相随。", meaning: "此签大吉，财运亨通，功名显达，福禄寿喜俱全。", level: .great),
        GuanyinSign(id: 85, title: "第八十五签 中平", content: "风云变幻未可知，出入谨慎莫迟疑。守旧待时终有望，时来运转不须悲。", meaning: "世事变幻莫测，宜谨慎行事，守旧等待时机，终将有好转。", level: .medium),
        GuanyinSign(id: 86, title: "第八十六签 下下", content: "花落水流红，闲愁万种同。前途多荆棘，步步总迷蒙。", meaning: "运势低迷，烦恼重重，前途多艰，寸步难行。", level: .poor),
        GuanyinSign(id: 87, title: "第八十七签 上吉", content: "喜雀登枝报佳音，千里迢迢喜气临。若问婚姻并子息，佳期吉日不须寻。", meaning: "喜事临门，有远方佳音，婚姻美满，子孙兴旺。", level: .good),
        GuanyinSign(id: 88, title: "第八十八签 中平", content: "求财望事却迟疑，只恐劳心力不支。不如暂且休动念，待得花开结实时。", meaning: "求财谋事恐难成功，不如暂时放下，待时机成熟。", level: .medium),
        GuanyinSign(id: 89, title: "第八十九签 下下", content: "身在樊笼意未休，困兽犹斗出无由。不如暂时休战事，待得云开月再游。", meaning: "处境艰难，如同困兽，不宜强求，宜暂避锋芒。", level: .bad),
        GuanyinSign(id: 90, title: "第九十签 中平", content: "花开花谢总有时，人情冷暖世事知。知足常乐心自静，莫为浮名费心思。", meaning: "凡事有其定数，无需强求，知足常乐，内心自得清净。", level: .medium),

        // --- 最后的签 (91-100) 需要你继续填充 ---
        GuanyinSign(id: 91, title: "第九十一签 中平", content: "枯木逢春又发荣，几枝花果满枝生。可惜枝头风吹动，一场花果又飘零。", meaning: "运势反复不定，有得有失，需谨慎经营。", level: .medium),
        GuanyinSign(id: 92, title: "第九十二签 下下", content: "一片白云遮太虚，谁知此日得安居。若逢贵客能相助，自有财帛上门来。", meaning: "前途未卜，阻碍重重，若无贵人相助，恐难有进展。", level: .poor),
        GuanyinSign(id: 93, title: "第九十三签 上吉", content: "太公家业八十成，月出光辉四海明。命里有时终须有，不须碌碌苦劳心。", meaning: "此签预示大器晚成，最终功成名就，一切自有定数。", level: .good),
        GuanyinSign(id: 94, title: "第九十四签 中平", content: "眼前欢喜未为欢，危中有虑未安然。劝君暂且守旧地，恐防日后事艰难。", meaning: "眼前虽有小吉，但潜藏危机，宜保守行事。", level: .medium),
        GuanyinSign(id: 95, title: "第九十五签 上上", content: "宝剑出匣耀光辉，扫尽尘埃见太平。百事称心皆如意，福禄寿喜永相随。", meaning: "此签为大吉之兆，一切障碍消除，所求皆得，福寿绵长。", level: .great),
        GuanyinSign(id: 96, title: "第九十六签 下下", content: "身在樊笼意未休，困兽犹斗出无由.不如暂时休战事，待得云开月再游。", meaning: "处境艰难，如同困境中的野兽，不宜强求，宜暂避锋芒。", level: .bad),
        GuanyinSign(id: 97, title: "第九十七签 中平", content: "高山流水意如何，知音难遇奈尔何。莫言他日无相逢，自有高人指迷津。", meaning: "怀才不遇，知音难求，但终有贵人相助，指点迷津。", level: .medium),
        GuanyinSign(id: 98, title: "第九十八签 上吉", content: "春风得意马蹄疾，一日看尽长安花。少年得志多机遇，功成名就享荣华。", meaning: "此签大吉，年轻有为，机遇众多，事业有成，名利双收。", level: .good),
        GuanyinSign(id: 99, title: "第九十九签 中平", content: "花开花谢皆由天，半点不由人作主。若要事事皆如意，除非菩萨保佑汝。", meaning: "世事无常，人力有限，凡事顺其自然，多行善事求福报。", level: .medium),
        GuanyinSign(id: 100, title: "第一百签 上上", content: "一帆风顺任君行，富贵荣华得安宁。若遇贵人相扶助，金玉满堂福寿增。", meaning: "此签为观音百签之首，大吉大利，凡事顺遂，富贵双全，福寿绵长。", level: .great)
    ]
}
