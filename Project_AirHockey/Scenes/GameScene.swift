import SpriteKit

class GameScene: SKScene, SKPhysicsContactDelegate {

    enum GameMode {
        case onePlayer
        case twoPlayer
    }

    // MARK: - Nodes

    private var puck: SKShapeNode!
    private var playerPaddle: SKShapeNode!
    private var enemyPaddle: SKShapeNode!

    private var hasSetupScene = false
    private var pauseButton: SKShapeNode!
    private var pauseOverlay: SKNode?
    private var gameOverOverlay: SKNode?
    private var isGamePaused = false
    
    private var playerScoreLabel: SKLabelNode!
    private var enemyScoreLabel: SKLabelNode!

    // MARK: - Game Values

    private var playerScore = 0
    private var enemyScore = 0
    private let gameMode: GameMode

    private let puckRadius: CGFloat = 20
    private let paddleRadius: CGFloat = 42
    private let winningScore = 7
    private let borderInset: CGFloat = 4
    private let maxPuckSpeed: CGFloat = 950
    private let stuckEdgePadding: CGFloat = 12
    private var goalOpeningHeight: CGFloat {
        size.height * 0.28
    }
    private var goalMinY: CGFloat {
        (size.height - goalOpeningHeight) / 2
    }
    private var goalMaxY: CGFloat {
        (size.height + goalOpeningHeight) / 2
    }

    private enum PaddleSide {
        case player
        case enemy
    }

    private var activePaddleTouches: [ObjectIdentifier: PaddleSide] = [:]
    private var isResettingPuck = false
    private var isGoalFrozen = false
    private var shouldLaunchPuckAfterResume = false
    private var pendingServeSide: PaddleSide?

    // MARK: - Scene Life Cycle

    init(size: CGSize, gameMode: GameMode = .twoPlayer) {
        self.gameMode = gameMode
        super.init(size: size)
    }

    required init?(coder aDecoder: NSCoder) {
        gameMode = .twoPlayer
        super.init(coder: aDecoder)
    }

    override func didMove(to view: SKView) {
        guard !hasSetupScene else {
            return
        }

        hasSetupScene = true
        backgroundColor = SKColor(red: 54/255, green: 100/255, blue: 156/255, alpha: 1)
        AudioManager.shared.playBackgroundMusic()

        setupPhysicsWorld()
        setupCourt()
        setupScoreLabels()
        setupPuck()
        setupPaddles()
        launchPuck()
        setupPauseButton()
        
    }

    // MARK: - Setup

    private func setupPhysicsWorld() {
        physicsWorld.gravity = .zero
        physicsWorld.contactDelegate = self

        setupWallPhysics()
    }

    private func setupWallPhysics() {
        addWall(from: CGPoint(x: 0, y: 0),
                to: CGPoint(x: size.width, y: 0))
        addWall(from: CGPoint(x: 0, y: size.height),
                to: CGPoint(x: size.width, y: size.height))

        addWall(from: CGPoint(x: 0, y: 0),
                to: CGPoint(x: 0, y: goalMinY))
        addWall(from: CGPoint(x: 0, y: goalMaxY),
                to: CGPoint(x: 0, y: size.height))

        addWall(from: CGPoint(x: size.width, y: 0),
                to: CGPoint(x: size.width, y: goalMinY))
        addWall(from: CGPoint(x: size.width, y: goalMaxY),
                to: CGPoint(x: size.width, y: size.height))
    }

    private func addWall(from startPoint: CGPoint, to endPoint: CGPoint) {
        let wall = SKNode()
        wall.physicsBody = SKPhysicsBody(edgeFrom: startPoint, to: endPoint)
        wall.physicsBody?.categoryBitMask = PhysicsCategory.wall
        wall.physicsBody?.collisionBitMask = PhysicsCategory.puck
        wall.physicsBody?.contactTestBitMask = PhysicsCategory.none
        wall.physicsBody?.friction = 0
        wall.physicsBody?.restitution = 1
        addChild(wall)
    }

    private func setupCourt() {
        let borderYellow = SKColor(red: 225/255, green: 230/255, blue: 50/255, alpha: 1)

        // 外框，中間左右保留球門缺口
        drawCourtLine(from: CGPoint(x: borderInset, y: borderInset),
                      to: CGPoint(x: size.width - borderInset, y: borderInset),
                      color: borderYellow,
                      lineWidth: 8)
        drawCourtLine(from: CGPoint(x: borderInset, y: size.height - borderInset),
                      to: CGPoint(x: size.width - borderInset, y: size.height - borderInset),
                      color: borderYellow,
                      lineWidth: 8)
        drawCourtLine(from: CGPoint(x: borderInset, y: borderInset),
                      to: CGPoint(x: borderInset, y: goalMinY),
                      color: borderYellow,
                      lineWidth: 8)
        drawCourtLine(from: CGPoint(x: borderInset, y: goalMaxY),
                      to: CGPoint(x: borderInset, y: size.height - borderInset),
                      color: borderYellow,
                      lineWidth: 8)
        drawCourtLine(from: CGPoint(x: size.width - borderInset, y: borderInset),
                      to: CGPoint(x: size.width - borderInset, y: goalMinY),
                      color: borderYellow,
                      lineWidth: 8)
        drawCourtLine(from: CGPoint(x: size.width - borderInset, y: goalMaxY),
                      to: CGPoint(x: size.width - borderInset, y: size.height - borderInset),
                      color: borderYellow,
                      lineWidth: 8)

        // 中線
        let centerLine = SKShapeNode(rectOf: CGSize(width: 4, height: size.height))
        centerLine.position = CGPoint(x: size.width / 2, y: size.height / 2)
        centerLine.fillColor = .white
        centerLine.strokeColor = .white
        centerLine.alpha = 0.7
        centerLine.zPosition = 1
        addChild(centerLine)

        // 中圈
        let centerCircle = SKShapeNode(circleOfRadius: size.height * 0.18)
        centerCircle.position = CGPoint(x: size.width / 2, y: size.height / 2)
        centerCircle.strokeColor = .white
        centerCircle.lineWidth = 3
        centerCircle.fillColor = .clear
        centerCircle.alpha = 0.8
        centerCircle.zPosition = 1
        addChild(centerCircle)

        setupGoalHalfCircles()
    }

    private func drawCourtLine(from startPoint: CGPoint, to endPoint: CGPoint, color: SKColor, lineWidth: CGFloat) {
        let path = CGMutablePath()
        path.move(to: startPoint)
        path.addLine(to: endPoint)

        let line = SKShapeNode(path: path)
        line.strokeColor = color
        line.lineWidth = lineWidth
        line.lineCap = .butt
        line.zPosition = 1
        addChild(line)
    }

    private func setupGoalHalfCircles() {
        let goalRadius = goalOpeningHeight / 2
        let centerY = size.height / 2

        let leftGoalPath = CGMutablePath()
        leftGoalPath.addArc(center: CGPoint(x: 0, y: centerY),
                            radius: goalRadius,
                            startAngle: -.pi / 2,
                            endAngle: .pi / 2,
                            clockwise: false)

        let leftGoalLine = SKShapeNode(path: leftGoalPath)
        leftGoalLine.strokeColor = .white
        leftGoalLine.lineWidth = 3
        leftGoalLine.fillColor = .clear
        leftGoalLine.alpha = 0.9
        leftGoalLine.zPosition = 2
        addChild(leftGoalLine)

        let rightGoalPath = CGMutablePath()
        rightGoalPath.addArc(center: CGPoint(x: size.width, y: centerY),
                             radius: goalRadius,
                             startAngle: .pi / 2,
                             endAngle: -.pi / 2,
                             clockwise: false)

        let rightGoalLine = SKShapeNode(path: rightGoalPath)
        rightGoalLine.strokeColor = .white
        rightGoalLine.lineWidth = 3
        rightGoalLine.fillColor = .clear
        rightGoalLine.alpha = 0.9
        rightGoalLine.zPosition = 2
        addChild(rightGoalLine)
    }

    private func setupScoreLabels() {
        playerScoreLabel = SKLabelNode(text: "0")
        playerScoreLabel.fontName = "AvenirNext-Bold"
        playerScoreLabel.fontSize = 44
        playerScoreLabel.fontColor = .white
        playerScoreLabel.position = CGPoint(x: size.width * 0.35, y: size.height - 60)
        playerScoreLabel.zPosition = 20
        addChild(playerScoreLabel)

        enemyScoreLabel = SKLabelNode(text: "0")
        enemyScoreLabel.fontName = "AvenirNext-Bold"
        enemyScoreLabel.fontSize = 44
        enemyScoreLabel.fontColor = .white
        enemyScoreLabel.position = CGPoint(x: size.width * 0.65, y: size.height - 60)
        enemyScoreLabel.zPosition = 20
        addChild(enemyScoreLabel)
    }

    private func setupPuck() {
        puck = SKShapeNode(circleOfRadius: puckRadius)
        puck.fillColor = .white
        puck.strokeColor = .clear
        puck.position = CGPoint(x: size.width / 2, y: size.height / 2)
        puck.zPosition = 10

        let body = SKPhysicsBody(circleOfRadius: puckRadius)
        body.categoryBitMask = PhysicsCategory.puck
        body.collisionBitMask = PhysicsCategory.wall | PhysicsCategory.paddle
        body.contactTestBitMask = PhysicsCategory.wall | PhysicsCategory.paddle
        body.affectedByGravity = false
        body.allowsRotation = false
        body.friction = 0
        body.linearDamping = 0.22
        body.angularDamping = 0
        body.restitution = 0.98

        puck.physicsBody = body
        addChild(puck)
    }

    private func setupPaddles() {
        playerPaddle = createPaddle(color: SettingsManager.shared.playerOneColor)
        playerPaddle.position = CGPoint(x: size.width * 0.25, y: size.height / 2)
        addChild(playerPaddle)

        enemyPaddle = createPaddle(color: SettingsManager.shared.playerTwoColor)
        enemyPaddle.position = CGPoint(x: size.width * 0.75, y: size.height / 2)
        addChild(enemyPaddle)
    }

    private func applyPaddleSettings() {
        playerPaddle.fillColor = SettingsManager.shared.playerOneColor
        enemyPaddle.fillColor = SettingsManager.shared.playerTwoColor
    }

    private func createPaddle(color: SKColor) -> SKShapeNode {
        let paddle = SKShapeNode(circleOfRadius: paddleRadius)
        paddle.fillColor = color
        paddle.strokeColor = .clear
        paddle.zPosition = 9

        let body = SKPhysicsBody(circleOfRadius: paddleRadius)
        body.categoryBitMask = PhysicsCategory.paddle
        body.collisionBitMask = PhysicsCategory.puck
        body.contactTestBitMask = PhysicsCategory.puck
        body.affectedByGravity = false
        body.allowsRotation = false
        body.isDynamic = false
        body.friction = 0
        body.restitution = 0.95

        paddle.physicsBody = body

        let center = SKShapeNode(circleOfRadius: paddleRadius * 0.44)
        center.fillColor = SKColor(red: 45/255, green: 95/255, blue: 150/255, alpha: 1)
        center.strokeColor = .clear
        center.zPosition = 10
        paddle.addChild(center)

        let star = SKShapeNode(path: makeStarPath(radius: paddleRadius * 0.28))
        star.fillColor = .white
        star.strokeColor = .clear
        star.zPosition = 11
        paddle.addChild(star)

        return paddle
    }

    private func makeStarPath(radius: CGFloat) -> CGPath {
        let path = CGMutablePath()
        let points = 5
        let innerRadius = radius * 0.42
        let angleStep = CGFloat.pi / CGFloat(points)
        let startAngle = -CGFloat.pi / 2

        for index in 0..<(points * 2) {
            let currentRadius = index.isMultiple(of: 2) ? radius : innerRadius
            let angle = startAngle + CGFloat(index) * angleStep
            let point = CGPoint(x: cos(angle) * currentRadius, y: sin(angle) * currentRadius)

            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }

        path.closeSubpath()
        return path
    }

    // MARK: - Puck Movement

    private func launchPuck() {
        let randomY = CGFloat.random(in: -180...180)
        let directionX: CGFloat = Bool.random() ? 1 : -1

        puck.physicsBody?.velocity = CGVector(dx: 350 * directionX, dy: randomY)
    }

    private func launchPuck(from serveSide: PaddleSide) {
        let randomY = CGFloat.random(in: -160...160)
        let directionX: CGFloat = serveSide == .player ? 1 : -1

        puck.physicsBody?.velocity = CGVector(dx: 350 * directionX, dy: randomY)
    }

    private func resetPuck() {
        isResettingPuck = true
        puck.position = CGPoint(x: size.width / 2, y: size.height / 2)
        puck.physicsBody?.velocity = .zero
        puck.removeAction(forKey: "launchPuckAfterReset")

        let wait = SKAction.wait(forDuration: 0.4)
        let relaunch = SKAction.run { [weak self] in
            guard let self else { return }

            self.isResettingPuck = false
            if self.isGamePaused {
                self.shouldLaunchPuckAfterResume = true
            } else {
                self.launchPuck()
            }
        }

        puck.run(SKAction.sequence([wait, relaunch]), withKey: "launchPuckAfterReset")
    }

    // MARK: - Touch Control

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let firstTouch = touches.first else { return }

        let location = firstTouch.location(in: self)
        let tappedNodes = nodes(at: location)

        if gameOverOverlay != nil {
            if tappedNodes.contains(where: { $0.name == "playAgainButton" }) {
                AudioManager.shared.playButtonClick()
                restartGame()
                return
            }

            if tappedNodes.contains(where: { $0.name == "returnToMainMenuButton" }) {
                AudioManager.shared.playButtonClick()
                goToMainMenu()
                return
            }

            return
        }

        // 如果暫停選單已經打開，只處理暫停選單上的按鈕
        if isGamePaused {
            if tappedNodes.contains(where: { $0.name == "resumeButton" }) {
                AudioManager.shared.playButtonClick()
                resumeGame()
                return
            }

            if tappedNodes.contains(where: { $0.name == "mainMenuButton" }) {
                AudioManager.shared.playButtonClick()
                goToMainMenu()
                return
            }

            if tappedNodes.contains(where: { $0.name == "settingButton" }) {
                AudioManager.shared.playButtonClick()
                goToSettingsScene()
                return
            }

            return
        }

        guard !isGoalFrozen else { return }

        // 點擊暫停按鈕
        if tappedNodes.contains(where: { $0.name == "pauseButton" }) {
            AudioManager.shared.playButtonClick()
            showPauseOverlay()
            return
        }

        // 2P 模式：左邊玩家控制藍色 paddle，右邊玩家控制紅色 paddle
        for touch in touches {
            let touchLocation = touch.location(in: self)
            let touchID = ObjectIdentifier(touch)

            if playerPaddle.contains(touchLocation) {
                activePaddleTouches[touchID] = .player
            } else if gameMode == .twoPlayer && enemyPaddle.contains(touchLocation) {
                activePaddleTouches[touchID] = .enemy
            }
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !isGamePaused else { return }
        guard !isGoalFrozen else { return }

        for touch in touches {
            let touchID = ObjectIdentifier(touch)
            guard let paddleSide = activePaddleTouches[touchID] else { continue }

            let location = touch.location(in: self)
            movePaddle(paddleSide, to: location)
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        removeActiveTouches(touches)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        removeActiveTouches(touches)
    }

    private func removeActiveTouches(_ touches: Set<UITouch>) {
        for touch in touches {
            activePaddleTouches.removeValue(forKey: ObjectIdentifier(touch))
        }
    }

    private func movePaddle(_ paddleSide: PaddleSide, to location: CGPoint) {
        let minY = paddleRadius + 8
        let maxY = size.height - paddleRadius - 8

        let minX: CGFloat
        let maxX: CGFloat
        let paddle: SKShapeNode

        switch paddleSide {
        case .player:
            minX = paddleRadius + 8
            maxX = size.width / 2 - paddleRadius
            paddle = playerPaddle
        case .enemy:
            minX = size.width / 2 + paddleRadius
            maxX = size.width - paddleRadius - 8
            paddle = enemyPaddle
        }

        let clampedX = min(max(location.x, minX), maxX)
        let clampedY = min(max(location.y, minY), maxY)

        paddle.position = CGPoint(x: clampedX, y: clampedY)
    }

    // MARK: - Game Loop

    override func update(_ currentTime: TimeInterval) {
        guard !isGamePaused else { return }
        guard !isGoalFrozen else { return }

        if gameMode == .onePlayer {
            moveEnemyPaddle()
        }

        checkGoal()
        keepPuckInPlayableArea()
        maintainPuckSpeed()
        unstickPuckIfNeeded()
    }

    private func moveEnemyPaddle() {
        let minX = size.width / 2 + paddleRadius
        let maxX = size.width - paddleRadius - 8
        let minY = paddleRadius + 8
        let maxY = size.height - paddleRadius - 8

        let targetY = puck.position.y
        let targetX = size.width * 0.75
        let aiSpeed: CGFloat = 5.0

        let dx = targetX - enemyPaddle.position.x
        let dy = targetY - enemyPaddle.position.y

        enemyPaddle.position.x += dx * 0.04
        enemyPaddle.position.y += min(max(dy, -aiSpeed), aiSpeed)

        enemyPaddle.position.x = min(max(enemyPaddle.position.x, minX), maxX)
        enemyPaddle.position.y = min(max(enemyPaddle.position.y, minY), maxY)
    }

    private func maintainPuckSpeed() {
        guard !isResettingPuck else { return }
        guard let body = puck.physicsBody else { return }

        let velocity = body.velocity
        let speed = sqrt(velocity.dx * velocity.dx + velocity.dy * velocity.dy)

        if speed < 55 {
            let angle = atan2(velocity.dy, velocity.dx)
            let fallbackAngle: CGFloat

            if abs(velocity.dx) < 1 && abs(velocity.dy) < 1 {
                fallbackAngle = Bool.random() ? 0.35 : -0.35
            } else {
                fallbackAngle = angle
            }

            body.velocity = CGVector(dx: cos(fallbackAngle) * 90,
                                     dy: sin(fallbackAngle) * 90)
            return
        }

        if speed > maxPuckSpeed {
            let angle = atan2(velocity.dy, velocity.dx)
            body.velocity = CGVector(dx: cos(angle) * maxPuckSpeed,
                                     dy: sin(angle) * maxPuckSpeed)
        }
    }

    private func keepPuckInPlayableArea() {
        guard !isResettingPuck else { return }
        guard let body = puck.physicsBody else { return }

        var correctedPosition = puck.position
        var correctedVelocity = body.velocity
        let minY = puckRadius
        let maxY = size.height - puckRadius
        let inGoalOpening = puck.position.y >= goalMinY && puck.position.y <= goalMaxY

        correctedPosition.y = min(max(correctedPosition.y, minY), maxY)

        if !inGoalOpening {
            let minX = puckRadius
            let maxX = size.width - puckRadius

            if correctedPosition.x < minX {
                correctedPosition.x = minX
                correctedVelocity.dx = abs(correctedVelocity.dx) + 80
            } else if correctedPosition.x > maxX {
                correctedPosition.x = maxX
                correctedVelocity.dx = -abs(correctedVelocity.dx) - 80
            }
        }

        let escapedTooFar = puck.position.x < -puckRadius * 3 ||
            puck.position.x > size.width + puckRadius * 3 ||
            puck.position.y < -puckRadius * 3 ||
            puck.position.y > size.height + puckRadius * 3

        if escapedTooFar {
            correctedPosition = CGPoint(x: size.width / 2, y: size.height / 2)
            let directionX: CGFloat = puck.position.x < size.width / 2 ? 1 : -1
            correctedVelocity = CGVector(dx: 320 * directionX, dy: CGFloat.random(in: -140...140))
        }

        if correctedPosition != puck.position {
            puck.position = correctedPosition
            body.velocity = correctedVelocity
        }
    }

    private func unstickPuckIfNeeded() {
        guard !isResettingPuck else { return }
        guard let body = puck.physicsBody else { return }

        var velocity = body.velocity
        var changedVelocity = false

        let nearHorizontalWall = puck.position.y <= puckRadius + stuckEdgePadding ||
            puck.position.y >= size.height - puckRadius - stuckEdgePadding

        if nearHorizontalWall && abs(velocity.dy) < 90 {
            let directionY: CGFloat = puck.position.y < size.height / 2 ? 1 : -1
            velocity.dy = directionY * CGFloat.random(in: 110...180)
            changedVelocity = true
        }

        let nearVerticalWall = (puck.position.x <= puckRadius + stuckEdgePadding ||
            puck.position.x >= size.width - puckRadius - stuckEdgePadding) &&
            !(puck.position.y >= goalMinY && puck.position.y <= goalMaxY)

        if nearVerticalWall && abs(velocity.dx) < 90 {
            let directionX: CGFloat = puck.position.x < size.width / 2 ? 1 : -1
            velocity.dx = directionX * CGFloat.random(in: 110...180)
            changedVelocity = true
        }

        if changedVelocity {
            body.velocity = velocity
        }
    }

    // MARK: - Goal Check

    private func checkGoal() {
        guard !isResettingPuck else { return }

        guard puck.position.y >= goalMinY && puck.position.y <= goalMaxY else {
            return
        }

        // 左邊球門：敵人得分
        if puck.position.x < -puckRadius {
            handleGoal(scoredByPlayer: false)
        }

        // 右邊球門：玩家得分
        if puck.position.x > size.width + puckRadius {
            handleGoal(scoredByPlayer: true)
        }
    }

    private func handleGoal(scoredByPlayer: Bool) {
        guard !isGoalFrozen else { return }

        if scoredByPlayer {
            playerScore += 1
            pendingServeSide = .enemy
        } else {
            enemyScore += 1
            pendingServeSide = .player
        }

        updateScoreLabels()
        AudioManager.shared.playScore()
        freezeAfterGoal(scoredByPlayer: scoredByPlayer)
    }

    private func freezeAfterGoal(scoredByPlayer: Bool) {
        isGoalFrozen = true
        activePaddleTouches.removeAll()
        puck.removeAction(forKey: "launchPuckAfterReset")
        puck.physicsBody?.velocity = .zero
        physicsWorld.speed = 0

        showGoalText()

        let wait = SKAction.wait(forDuration: 2.0)
        let finishGoalSequence = SKAction.run { [weak self] in
            self?.finishGoalSequence()
        }

        run(SKAction.sequence([wait, finishGoalSequence]), withKey: "goalFreezeSequence")
    }

    private func showGoalText() {
        childNode(withName: "goalTextLabel")?.removeFromParent()

        let label = SKLabelNode(text: "GOAL")
        label.name = "goalTextLabel"
        label.fontName = "AvenirNext-Heavy"
        label.fontSize = min(size.width * 0.18, 150)
        label.fontColor = .white
        label.position = CGPoint(x: size.width / 2, y: size.height / 2)
        label.horizontalAlignmentMode = .center
        label.verticalAlignmentMode = .center
        label.zPosition = 1500
        addChild(label)
    }

    private func finishGoalSequence() {
        childNode(withName: "goalTextLabel")?.removeFromParent()

        if playerScore >= winningScore || enemyScore >= winningScore {
            showGameOverOverlay()
            return
        }

        guard let serveSide = pendingServeSide else { return }

        preparePuckForServe(from: serveSide)
        pendingServeSide = nil
        isGoalFrozen = false
        physicsWorld.speed = 1
        launchPuck(from: serveSide)
    }

    private func preparePuckForServe(from serveSide: PaddleSide) {
        let serveX: CGFloat

        switch serveSide {
        case .player:
            serveX = size.width * 0.25
            playerPaddle.position = CGPoint(x: size.width * 0.25, y: size.height / 2)
        case .enemy:
            serveX = size.width * 0.75
            enemyPaddle.position = CGPoint(x: size.width * 0.75, y: size.height / 2)
        }

        puck.position = CGPoint(x: serveX, y: size.height / 2)
        puck.physicsBody?.velocity = .zero
    }

    private func showGameOverOverlay() {
        removeAction(forKey: "goalFreezeSequence")
        AudioManager.shared.stopBackgroundMusic()
        gameOverOverlay?.removeFromParent()
        pauseOverlay?.removeFromParent()
        pauseOverlay = nil
        isGamePaused = false
        isGoalFrozen = true
        activePaddleTouches.removeAll()
        puck.physicsBody?.velocity = .zero
        physicsWorld.speed = 0

        let overlay = SKNode()
        overlay.name = "gameOverOverlay"
        overlay.zPosition = 2000

        let playerWon = playerScore > enemyScore
        let winColor = SKColor(red: 102/255, green: 219/255, blue: 128/255, alpha: 0.72)
        let loseColor = SKColor(red: 126/255, green: 40/255, blue: 70/255, alpha: 0.78)

        let leftOverlay = SKShapeNode(rectOf: CGSize(width: size.width / 2, height: size.height))
        leftOverlay.name = "gameOverOverlayBackground"
        leftOverlay.position = CGPoint(x: size.width * 0.25, y: size.height / 2)
        leftOverlay.fillColor = playerWon ? winColor : loseColor
        leftOverlay.strokeColor = .clear
        leftOverlay.zPosition = 2000
        overlay.addChild(leftOverlay)

        let rightOverlay = SKShapeNode(rectOf: CGSize(width: size.width / 2, height: size.height))
        rightOverlay.name = "gameOverOverlayBackground"
        rightOverlay.position = CGPoint(x: size.width * 0.75, y: size.height / 2)
        rightOverlay.fillColor = playerWon ? loseColor : winColor
        rightOverlay.strokeColor = .clear
        rightOverlay.zPosition = 2000
        overlay.addChild(rightOverlay)

        let leftResultLabel = createOverlayLabel(
            title: playerWon ? "WIN" : "LOSE",
            name: "leftGameResultLabel",
            position: CGPoint(x: size.width * 0.27, y: size.height * 0.50),
            fontSize: 86
        )
        leftResultLabel.zRotation = .pi / 2
        overlay.addChild(leftResultLabel)

        let rightResultLabel = createOverlayLabel(
            title: playerWon ? "LOSE" : "WIN",
            name: "rightGameResultLabel",
            position: CGPoint(x: size.width * 0.73, y: size.height * 0.50),
            fontSize: 86
        )
        rightResultLabel.zRotation = -.pi / 2
        overlay.addChild(rightResultLabel)

        let playAgainButton = createOverlayLabel(
            title: "Play Again",
            name: "playAgainButton",
            position: CGPoint(x: size.width * 0.67, y: size.height * 0.08),
            fontSize: 44
        )
        overlay.addChild(playAgainButton)

        let mainMenuButton = createOverlayLabel(
            title: "Main menu",
            name: "returnToMainMenuButton",
            position: CGPoint(x: size.width * 0.33, y: size.height * 0.08),
            fontSize: 44
        )
        overlay.addChild(mainMenuButton)

        gameOverOverlay = overlay
        addChild(overlay)

        playGameResultSound()
    }

    private func playGameResultSound() {
        if gameMode == .twoPlayer {
            AudioManager.shared.playGameWin()
            return
        }

        if playerScore > enemyScore {
            AudioManager.shared.playGameWin()
        } else {
            AudioManager.shared.playGameOver()
        }
    }

    private func createOverlayLabel(title: String, name: String, position: CGPoint, fontSize: CGFloat) -> SKLabelNode {
        let label = SKLabelNode(text: title)
        label.name = name
        label.fontName = "AvenirNext-Heavy"
        label.fontSize = fontSize
        label.fontColor = .white
        label.position = position
        label.horizontalAlignmentMode = .center
        label.verticalAlignmentMode = .center
        label.zPosition = 2002
        return label
    }

    private func restartGame() {
        physicsWorld.speed = 1
        AudioManager.shared.stopBackgroundMusic()

        let gameScene = GameScene(size: size, gameMode: gameMode)
        gameScene.scaleMode = .resizeFill

        let transition = SKTransition.fade(withDuration: 0.4)
        view?.presentScene(gameScene, transition: transition)
    }

    private func updateScoreLabels() {
        playerScoreLabel.text = "\(playerScore)"
        enemyScoreLabel.text = "\(enemyScore)"
    }

    // MARK: - Contact

    func didBegin(_ contact: SKPhysicsContact) {
        let categories = contact.bodyA.categoryBitMask | contact.bodyB.categoryBitMask

        if categories == PhysicsCategory.puck | PhysicsCategory.paddle {
            handlePuckHitPaddle()
        }

        if categories == PhysicsCategory.puck | PhysicsCategory.wall {
            AudioManager.shared.playWallHit()
        }
    }

    private func handlePuckHitPaddle() {
        guard let body = puck.physicsBody else { return }
        AudioManager.shared.playPuckHit()

        let velocity = body.velocity
        let speed = sqrt(velocity.dx * velocity.dx + velocity.dy * velocity.dy)
        let hitPaddle: SKShapeNode = distance(from: puck.position, to: playerPaddle.position) <
            distance(from: puck.position, to: enemyPaddle.position) ? playerPaddle : enemyPaddle

        let hitOffset = (puck.position.y - hitPaddle.position.y) / paddleRadius
        let clampedOffset = min(max(hitOffset, -1), 1)
        let maxBounceAngle = CGFloat.pi * 0.34
        let bounceAngle = clampedOffset * maxBounceAngle
        let directionX: CGFloat = puck.position.x >= hitPaddle.position.x ? 1 : -1
        let newSpeed = min(max(speed * 1.18 + 120, 480), maxPuckSpeed)
        var newVelocity = CGVector(dx: cos(bounceAngle) * newSpeed * directionX,
                                   dy: sin(bounceAngle) * newSpeed)

        if abs(newVelocity.dy) < 70 {
            let fallbackYDirection: CGFloat

            if abs(velocity.dy) > 1 {
                fallbackYDirection = velocity.dy > 0 ? 1 : -1
            } else {
                fallbackYDirection = Bool.random() ? 1 : -1
            }

            newVelocity.dy = fallbackYDirection * 70
        }

        body.velocity = newVelocity
    }

    private func distance(from firstPoint: CGPoint, to secondPoint: CGPoint) -> CGFloat {
        let dx = firstPoint.x - secondPoint.x
        let dy = firstPoint.y - secondPoint.y
        return sqrt(dx * dx + dy * dy)
    }
    // MARK: - Pause

    private func setupPauseButton() {
        let radius: CGFloat = 34

        pauseButton = SKShapeNode(circleOfRadius: radius)
        pauseButton.name = "pauseButton"
        pauseButton.position = CGPoint(x: size.width / 2, y: size.height - 58)
        pauseButton.fillColor = .clear
        pauseButton.strokeColor = .white
        pauseButton.lineWidth = 4
        pauseButton.alpha = 0.8
        pauseButton.zPosition = 100
        addChild(pauseButton)

        let leftBar = SKShapeNode(rectOf: CGSize(width: 8, height: 32), cornerRadius: 2)
        leftBar.name = "pauseButton"
        leftBar.fillColor = .white
        leftBar.strokeColor = .clear
        leftBar.position = CGPoint(x: -8, y: 0)
        leftBar.zPosition = 101
        pauseButton.addChild(leftBar)

        let rightBar = SKShapeNode(rectOf: CGSize(width: 8, height: 32), cornerRadius: 2)
        rightBar.name = "pauseButton"
        rightBar.fillColor = .white
        rightBar.strokeColor = .clear
        rightBar.position = CGPoint(x: 8, y: 0)
        rightBar.zPosition = 101
        pauseButton.addChild(rightBar)
    }

    private func showPauseOverlay() {
        guard pauseOverlay == nil else { return }

        isGamePaused = true
        activePaddleTouches.removeAll()
        physicsWorld.speed = 0

        let overlay = SKNode()
        overlay.name = "pauseOverlay"
        overlay.zPosition = 1000

        // 灰色半透明背景
        let dimBackground = SKShapeNode(rectOf: CGSize(width: size.width, height: size.height))
        dimBackground.position = CGPoint(x: size.width / 2, y: size.height / 2)
        dimBackground.fillColor = SKColor.gray.withAlphaComponent(0.75)
        dimBackground.strokeColor = .clear
        dimBackground.name = "pauseOverlayBackground"
        dimBackground.zPosition = 1000
        overlay.addChild(dimBackground)

        // Resume Game
        let resumeButton = createPauseMenuTextButton(
            title: "return to game",
            name: "resumeButton",
            position: CGPoint(x: size.width / 2, y: size.height * 0.62)
        )
        overlay.addChild(resumeButton)

        // Main Menu
        let menuButton = createPauseMenuTextButton(
            title: "main menu",
            name: "mainMenuButton",
            position: CGPoint(x: size.width / 2, y: size.height * 0.48)
        )
        overlay.addChild(menuButton)

        // Setting
        let settingButton = createPauseMenuTextButton(
            title: "setting",
            name: "settingButton",
            position: CGPoint(x: size.width / 2, y: size.height * 0.34)
        )
        overlay.addChild(settingButton)

        pauseOverlay = overlay
        addChild(overlay)
    }

    func returnFromSettingsToPause() {
        applyPaddleSettings()
        isGamePaused = true
        activePaddleTouches.removeAll()
        physicsWorld.speed = 0

        if SettingsManager.shared.isSoundEnabled {
            AudioManager.shared.playBackgroundMusic()
        } else {
            AudioManager.shared.stopBackgroundMusic()
        }

        if pauseOverlay == nil {
            showPauseOverlay()
        }
    }

    private func createPauseMenuTextButton(title: String, name: String, position: CGPoint) -> SKLabelNode {
        let label = SKLabelNode(text: title)
        label.name = name
        label.fontName = "AvenirNext-Heavy"
        label.fontSize = 58
        label.fontColor = .black
        label.position = position
        label.zPosition = 1002
        return label
    }

    // MARK: - resume

    private func resumeGame() {
        isGamePaused = false
        physicsWorld.speed = 1

        pauseOverlay?.removeFromParent()
        pauseOverlay = nil

        if shouldLaunchPuckAfterResume {
            shouldLaunchPuckAfterResume = false
            launchPuck()
        }
    }

    private func goToMainMenu() {
        physicsWorld.speed = 1
        isGamePaused = false
        AudioManager.shared.stopBackgroundMusic()

        let menuScene = MenuScene(size: size)
        menuScene.scaleMode = .resizeFill

        let transition = SKTransition.fade(withDuration: 0.4)
        view?.presentScene(menuScene, transition: transition)
    }

    private func goToSettingsScene() {
        let settingsScene = SettingsScene(size: size, pausedGameScene: self)
        settingsScene.scaleMode = .resizeFill

        let transition = SKTransition.fade(withDuration: 0.4)
        view?.presentScene(settingsScene, transition: transition)
    }
}
