import SpriteKit

class MenuScene: SKScene {

    private let backgroundColorBlue = SKColor(red: 54/255, green: 100/255, blue: 156/255, alpha: 1)
    private let borderYellow = SKColor(red: 225/255, green: 230/255, blue: 50/255, alpha: 1)

    override func didMove(to view: SKView) {
        scaleMode = .resizeFill
        backgroundColor = backgroundColorBlue

        setupCourt()
        setupTitle()
        setupButtons()
    }

    // MARK: - Court Background

    private func setupCourt() {
        let borderWidth: CGFloat = 8

        // Yellow outer border
        let border = SKShapeNode(rect: CGRect(x: borderWidth / 2,
                                              y: borderWidth / 2,
                                              width: size.width - borderWidth,
                                              height: size.height - borderWidth))
        border.strokeColor = borderYellow
        border.lineWidth = borderWidth
        border.fillColor = .clear
        border.zPosition = 1
        addChild(border)

        // Center ellipse
        let ellipseWidth = size.width * 0.64
        let ellipseHeight = size.height * 0.26
        let ellipseRect = CGRect(x: -ellipseWidth / 2,
                                 y: -ellipseHeight / 2,
                                 width: ellipseWidth,
                                 height: ellipseHeight)

        let centerEllipse = SKShapeNode(ellipseIn: ellipseRect)
        centerEllipse.position = CGPoint(x: size.width / 2, y: size.height * 0.66)
        centerEllipse.strokeColor = .white
        centerEllipse.lineWidth = 3
        centerEllipse.fillColor = .clear
        centerEllipse.alpha = 0.9
        centerEllipse.zPosition = 2
        addChild(centerEllipse)

        // Left goal half circle
        let goalRadius = size.height * 0.105
        let leftGoalPath = CGMutablePath()
        leftGoalPath.addArc(center: CGPoint(x: 0, y: size.height * 0.50),
                            radius: goalRadius,
                            startAngle: -.pi / 2,
                            endAngle: .pi / 2,
                            clockwise: false)

        let leftGoal = SKShapeNode(path: leftGoalPath)
        leftGoal.strokeColor = .white
        leftGoal.lineWidth = 3
        leftGoal.fillColor = .clear
        leftGoal.alpha = 0.9
        leftGoal.zPosition = 2
        addChild(leftGoal)

        // Right goal half circle
        let rightGoalPath = CGMutablePath()
        rightGoalPath.addArc(center: CGPoint(x: size.width, y: size.height * 0.50),
                             radius: goalRadius,
                             startAngle: .pi / 2,
                             endAngle: -.pi / 2,
                             clockwise: false)

        let rightGoal = SKShapeNode(path: rightGoalPath)
        rightGoal.strokeColor = .white
        rightGoal.lineWidth = 3
        rightGoal.fillColor = .clear
        rightGoal.alpha = 0.9
        rightGoal.zPosition = 2
        addChild(rightGoal)
    }

    // MARK: - Title

    private func setupTitle() {
        let title = SKLabelNode(text: "Air Hockey")
        title.name = "titleLabel"

        // 如果你的電腦沒有這個字體，系統會自動 fallback
        title.fontName = "AvenirNext-Heavy"
        title.fontSize = size.width * 0.075
        title.fontColor = .white
        title.position = CGPoint(x: size.width / 2, y: size.height * 0.61)
        title.zPosition = 5
        addChild(title)

        // Yellow circle near title
        let yellowDot = SKShapeNode(circleOfRadius: size.width * 0.022)
        yellowDot.fillColor = borderYellow
        yellowDot.strokeColor = .clear
        yellowDot.position = CGPoint(x: size.width * 0.70, y: size.height * 0.76)
        yellowDot.zPosition = 6
        addChild(yellowDot)
    }

    // MARK: - Buttons

    private func setupButtons() {
        let buttonY = size.height * 0.24
        let buttonWidth = size.width * 0.22
        let buttonHeight = size.height * 0.10

        createButton(title: "Setting",
                     name: "settingButton",
                     position: CGPoint(x: size.width * 0.24, y: buttonY),
                     size: CGSize(width: buttonWidth, height: buttonHeight))

        createButton(title: "NewGame(2P)",
                     name: "newGameButton",
                     position: CGPoint(x: size.width * 0.50, y: buttonY),
                     size: CGSize(width: buttonWidth, height: buttonHeight))

        createButton(title: "NewGame(1P)",
                     name: "aboutButton",
                     position: CGPoint(x: size.width * 0.76, y: buttonY),
                     size: CGSize(width: buttonWidth, height: buttonHeight))
    }

    private func createButton(title: String, name: String, position: CGPoint, size: CGSize) {
        let button = SKShapeNode(rectOf: size, cornerRadius: 10)
        button.name = name
        button.position = position
        button.fillColor = .white
        button.strokeColor = .clear
        button.zPosition = 10

        let label = SKLabelNode(text: title)
        label.name = name
        label.fontName = "AvenirNext-Bold"
        label.fontSize = size.height * 0.35
        label.fontColor = .black
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.zPosition = 11

        button.addChild(label)
        addChild(button)
    }

    // MARK: - Touch Control

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }

        let location = touch.location(in: self)
        let tappedNodes = nodes(at: location)

        if tappedNodes.contains(where: { $0.name == "newGameButton" }) {
            AudioManager.shared.playButtonClick()
            goToGameScene(gameMode: .twoPlayer)
        }

        if tappedNodes.contains(where: { $0.name == "settingButton" }) {
            AudioManager.shared.playButtonClick()
            goToSettingsScene()
        }

        if tappedNodes.contains(where: { $0.name == "aboutButton" }) {
            AudioManager.shared.playButtonClick()
            goToGameScene(gameMode: .onePlayer)
        }
    }

    private func goToGameScene(gameMode: GameScene.GameMode) {
        let gameScene = GameScene(size: size, gameMode: gameMode)
        gameScene.scaleMode = .resizeFill

        let transition = SKTransition.fade(withDuration: 0.4)
        view?.presentScene(gameScene, transition: transition)
    }

    private func goToSettingsScene() {
        let settingsScene = SettingsScene(size: size)
        settingsScene.scaleMode = .resizeFill

        let transition = SKTransition.fade(withDuration: 0.4)
        view?.presentScene(settingsScene, transition: transition)
    }

}
