import Foundation
import Testing
@testable import ResourceMenubar

private func clearDefaults() {
    UserDefaults.standard.removeObject(forKey: "enabledResources")
    UserDefaults.standard.removeObject(forKey: "displayModes")
    UserDefaults.standard.removeObject(forKey: "refreshInterval")
}

@Suite("SystemStatsViewModel")
struct SystemStatsViewModelTests {
    @Test func initialStateHasNilStats() async {
        let vm = await SystemStatsViewModel(settings: AppSettings())
        let cpu = await vm.cpuUsage
        let mem = await vm.memoryUsage
        let net = await vm.networkUsage
        let disk = await vm.diskUsage
        #expect(cpu == nil)
        #expect(mem == nil)
        #expect(net == nil)
        #expect(disk == nil)
    }

    @Test func historyStartsEmpty() async {
        let vm = await SystemStatsViewModel(settings: AppSettings())
        let cpuH = await vm.cpuHistory
        let memH = await vm.memoryHistory
        let netH = await vm.networkInHistory
        let diskH = await vm.diskReadHistory
        #expect(cpuH.isEmpty)
        #expect(memH.isEmpty)
        #expect(netH.isEmpty)
        #expect(diskH.isEmpty)
    }

    @Test func collectOncePopulatesStats() async throws {
        clearDefaults()
        let vm = await SystemStatsViewModel(settings: AppSettings())
        await vm.collectOnce()
        let cpu = await vm.cpuUsage
        let mem = await vm.memoryUsage
        #expect(cpu != nil)
        #expect(mem != nil)
    }

    @Test func historyMaxLength() async {
        let vm = await SystemStatsViewModel(settings: AppSettings())
        let max = await vm.maxHistoryLength
        #expect(max == 30)
    }

    @Test func historyIsBoundedAtMaxLength() async throws {
        let vm = await SystemStatsViewModel(settings: AppSettings())
        // Call collectOnce 35 times — history should cap at 30
        for _ in 0..<35 {
            await vm.collectOnce()
        }
        let cpuH = await vm.cpuHistory
        #expect(cpuH.count <= 30)
    }
}
