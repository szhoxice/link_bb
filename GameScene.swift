import SpriteKit

final class GameScene: SKScene {

    private let storage = GameStateStorage()

    private var player = PlayerState(money: 100, day: 1)
    private var cafe = CafeState(tables: 1, serviceSpeedLevel: 1, priceLevel: 1)

    private var moneyLabel: SKLabelNode!
    private var dayLabel: SKLabelNode!

    private var tablesLabel: SKLabelNode!
    private var speedLabel: SKLabelNode!
    private var priceLabel: SKLabelNode!

    private var startDayButton: SKLabelNode!
    private var addTableButton: SKLabelNode!
    private var upgradeSpeedButton: SKLabelNode!
    private var upgradePriceButton: SKLabelNode!

    override func didMove(to view: SKView) {
        backgroundColor = .white
        loadStateIfNeeded()
        setupUI()
        updateAllLabels()
    }

    private func loadStateIfNeeded() {
        if let state = storage.load() {
            player = state.player
            cafe = state.cafe
        }
    }

    private func saveState() {
        let state = GameState(player: player, cafe: cafe)
        storage.save(state)
    }

    private func setupUI() {
        let centerX = frame.midX
        let topY = frame.maxY - 60

        moneyLabel = SKLabelNode(text: "")
        moneyLabel.fontSize = 24
        moneyLabel.fontColor = .black
        moneyLabel.position = CGPoint(x: centerX, y: topY)
        addChild(moneyLabel)

        dayLabel = SKLabelNode(text: "")
        dayLabel.fontSize = 20
        dayLabel.fontColor = .darkGray
        dayLabel.position = CGPoint(x: centerX, y: topY - 30)
        addChild(dayLabel)

        tablesLabel = SKLabelNode(text: "")
        tablesLabel.fontSize = 18
        tablesLabel.fontColor = .black
        tablesLabel.horizontalAlignmentMode = .left
        tablesLabel.position = CGPoint(x: frame.minX + 20, y: frame.midY + 80)
        addChild(tablesLabel)

        speedLabel = SKLabelNode(text: "")
        speedLabel.fontSize = 18
        speedLabel.fontColor = .black
        speedLabel.horizontalAlignmentMode = .left
        speedLabel.position = CGPoint(x: frame.minX + 20, y: frame.midY + 50)
        addChild(speedLabel)

        priceLabel = SKLabelNode(text: "")
        priceLabel.fontSize = 18
        priceLabel.fontColor = .black
        priceLabel.horizontalAlignmentMode = .left
        priceLabel.position = CGPoint(x: frame.minX + 20, y: frame.midY + 20)
        addChild(priceLabel)

        startDayButton = makeButton(text: "Открыть день", name: "startDayButton")
        startDayButton.position = CGPoint(x: centerX, y: frame.minY + 120)
        addChild(startDayButton)

        addTableButton = makeButton(text: "+ Стол (50)", name: "addTableButton")
        addTableButton.position = CGPoint(x: frame.maxX - 120, y: frame.midY + 80)
        addChild(addTableButton)

        upgradeSpeedButton = makeButton(text: "Скорость (80+)", name: "upgradeSpeedButton")
        upgradeSpeedButton.position = CGPoint(x: frame.maxX - 120, y: frame.midY + 40)
        addChild(upgradeSpeedButton)

        upgradePriceButton = makeButton(text: "Цены (100+)", name: "upgradePriceButton")
        upgradePriceButton.position = CGPoint(x: frame.maxX - 120, y: frame.midY)
        addChild(upgradePriceButton)
    }

    private func makeButton(text: String, name: String) -> SKLabelNode {
        let label = SKLabelNode(text: text)
        label.fontSize = 18
        label.fontColor = .systemBlue
        label.name = name
        return label
    }

    private func updateAllLabels() {
        moneyLabel.text = "Деньги: \(player.money)"
        dayLabel.text = "День: \(player.day)"

        tablesLabel.text = "Столы: \(cafe.tables)"
        speedLabel.text = "Скорость: \(cafe.serviceSpeedLevel)"
        priceLabel.text = "Цены: \(cafe.priceLevel)"
    }

    // MARK: - Логика дня

    private func simulateDay() {
        let customers = cafe.tables * 4 + cafe.serviceSpeedLevel * 3
        let incomePerCustomer = 10 * cafe.priceLevel
        let income = customers * incomePerCustomer

        runCustomerAnimation(count: customers) { [weak self] in
            guard let self = self else { return }
            self.player.money += income
            self.player.day += 1
            self.updateAllLabels()
            self.saveState()
        }
    }

    // MARK: - Анимация клиентов

    private func runCustomerAnimation(count: Int, completion: @escaping () -> Void) {
        let cafeEntranceY = frame.minY + 160
        let leftX = frame.minX + 40
        let rightX = frame.maxX - 40

        let maxVisible = min(count, 12)
        let delayBetween = 0.15

        let group = DispatchGroup()

        for i in 0..<maxVisible {
            group.enter()

            let customer = SKShapeNode(circleOfRadius: 10)
            customer.fillColor = .systemGreen
            customer.strokeColor = .clear

            let startX = Bool.random() ? leftX : rightX
            customer.position = CGPoint(x: startX, y: frame.minY - 20)
            addChild(customer)

            let targetX = centerXWithOffset(index: i, total: maxVisible)
            let targetY = cafeEntranceY + CGFloat(Int.random(in: -10...10))

            let appearDelay = SKAction.wait(forDuration: Double(i) * delayBetween)
            let moveIn = SKAction.move(to: CGPoint(x: targetX, y: targetY), duration: 0.5)
            moveIn.timingMode = .easeOut

            let wait = SKAction.wait(forDuration: 0.5)
            let moveOut = SKAction.moveBy(x: 0, y: 80, duration: 0.4)
            moveOut.timingMode = .easeIn

            let remove = SKAction.removeFromParent()

            let sequence = SKAction.sequence([
                appearDelay,
                moveIn,
                wait,
                moveOut,
                remove,
                SKAction.run { group.leave() }
            ])

            customer.run(sequence)
        }

        DispatchQueue.global().async {
            group.wait()
            DispatchQueue.main.async {
                completion()
            }
        }
    }

    private func centerXWithOffset(index: Int, total: Int) -> CGFloat {
        let base = frame.midX
        if total == 1 { return base }
        let span: CGFloat = 160
        let step = span / CGFloat(max(total - 1, 1))
        let offset = -span / 2 + CGFloat(index) * step
        return base + offset
    }

    // MARK: - Апгрейды

    private func buyTable() {
        let cost = 50
        guard player.money >= cost else { return }
        player.money -= cost
        cafe.tables += 1
        updateAllLabels()
        saveState()
    }

    private func upgradeSpeed() {
        let cost = 80 + (cafe.serviceSpeedLevel - 1) * 40
        guard player.money >= cost else { return }
        player.money -= cost
        cafe.serviceSpeedLevel += 1
        updateAllLabels()
        saveState()
    }

    private func upgradePrice() {
        let cost = 100 + (cafe.priceLevel - 1) * 50
        guard player.money >= cost else { return }
        player.money -= cost
        cafe.priceLevel += 1
        updateAllLabels()
        saveState()
    }

    // MARK: - Тач

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let nodes = nodes(at: location)

        if nodes.contains(where: { $0.name == "startDayButton" }) {
            simulateDay()
        } else if nodes.contains(where: { $0.name == "addTableButton" }) {
            buyTable()
        } else if nodes.contains(where: { $0.name == "upgradeSpeedButton" }) {
            upgradeSpeed()
        } else if nodes.contains(where: { $0.name == "upgradePriceButton" }) {
            upgradePrice()
        }
    }
}

