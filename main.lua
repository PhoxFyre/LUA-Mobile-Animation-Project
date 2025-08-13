-----------------------------------------------------------------------------------------
--
-- main.lua
--
-----------------------------------------------------------------------------------------

-- Load the widget library for creating UI elements like sliders and radio buttons
local widget = require("widget")

-- Load the audio library for sound playback
local sound = audio.loadSound("touchsound.mp3")  -- Replace with your actual sound file path

-- State to track if touch interactions are enabled or if sliders are active
local isTouchEnabled = true

-- Define the image sheet options with frame coordinates for each body part
local sheetOptions = {
    frames = {
        { x = 12, y = 10, width = 149, height = 70},  -- frame 1: Main Body
        { x = 11, y = 93, width = 56, height = 54},  -- frame 2: Mouth1
        { x = 70, y = 94, width = 56, height = 54},  -- frame 3: Mouth2
        { x = 127, y = 94, width = 54, height = 54}, -- frame 4: Mouth3
        { x = 182, y = 94, width = 54, height = 54}, -- frame 5: Mouth4
        { x = 13, y = 151, width = 70, height = 52}, -- frame 6: BackFin1
        { x = 85, y = 151, width = 62, height = 52}, -- frame 7: BackFin2
        { x = 148, y = 151, width = 62, height = 52},-- frame 8: BackFin3
        { x = 210, y = 151, width = 62, height = 52},-- frame 9: BackFin4
        { x = 273, y = 151, width = 62, height = 52},-- frame 10: BackFin5
        { x = 14, y = 219, width = 50, height = 27}, -- frame 11: Flipper1
        { x = 69, y = 219, width = 50, height = 27}, -- frame 12: Flipper2
        { x = 123, y = 219, width = 50, height = 27},-- frame 13: Flipper3
        { x = 178, y = 220, width = 67, height = 27},-- frame 14: AnalFin1
        { x = 250, y = 220, width = 67, height = 27},-- frame 15: AnalFin2
        { x = 144, y = 259, width = 32, height = 27},-- frame 16: SoftRay1
        { x = 176, y = 259, width = 32, height = 27},-- frame 17: SoftRay2
        { x = 207, y = 259, width = 32, height = 27},-- frame 18: SoftRay3
        { x = 13, y = 256, width = 65, height = 35}, -- frame 19: TopFin
        { x = 83, y = 256, width = 61, height = 28}, -- frame 20: RearFin
    }
}

-- Load the image sheet using the defined sheet options
local imageSheet = graphics.newImageSheet("kingfossil.png", sheetOptions)

-- Define sequence data for animations of each body part
local sequenceData = {
    { name = "mainBody", frames = { 1 }, time = 500, loopCount = 1 },
    { name = "mouth", frames = { 2, 3, 4, 5 }, time = 800, loopCount = 1 },
    { name = "mouthRev", frames = { 5, 4, 3, 2 }, time = 800, loopCount = 1 },
    { name = "caudalFin", frames = { 6, 7, 8, 9, 10 }, time = 1000, loopCount = 1 },
    { name = "caudalFinRev", frames = { 10, 9, 8, 7, 6 }, time = 1000, loopCount = 1 },
    { name = "pelvicFin", frames = { 11, 12, 13 }, time = 600, loopCount = 1 },
    { name = "pelvicFinRev", frames = { 13, 12, 11 }, time = 600, loopCount = 1 },
    { name = "analFinRev", frames = { 14, 15 }, time = 400, loopCount = 1 },
    { name = "analFin", frames = { 15, 14 }, time = 400, loopCount = 1 },
    { name = "softRay", frames = { 16, 17, 18 }, time = 500, loopCount = 1 },
    { name = "softRayRev", frames = { 18, 17, 16 }, time = 500, loopCount = 1 },
    { name = "topFin", frames = { 19 }, time = 500, loopCount = 1 },
    { name = "rearFin", frames = { 20 }, time = 500, loopCount = 1 }
}

-- Create a group to hold all sprites
local spriteGroup = display.newGroup()

-- Function to create and initialize a sprite
local function createSprite(imageSheet, sequenceData, x, y, sequence)
    local sprite = display.newSprite(imageSheet, sequenceData)
    sprite.x, sprite.y = x, y
    sprite:setSequence(sequence) -- Set the initial sequence for the sprite
    sprite:pause()               -- Pause on the first frame
    sprite:setFrame(1)           -- Ensure the sprite starts at frame 1
    spriteGroup:insert(sprite)   -- Add sprite to the group
    return sprite
end

-- Initialize all sprites with their respective positions and sequences
local mainBodySprite = createSprite(imageSheet, sequenceData, display.contentCenterX - 30, display.contentCenterY - 80, "mainBody")
local mouthSprite = createSprite(imageSheet, sequenceData, mainBodySprite.x - 55, mainBodySprite.y + 22, "mouth")
local caudalFinSprite = createSprite(imageSheet, sequenceData, mainBodySprite.x + 103, mainBodySprite.y + 7, "caudalFin")
local pelvicFinSprite = createSprite(imageSheet, sequenceData, mainBodySprite.x - 7, mainBodySprite.y + 34, "pelvicFin")
local analFinSprite = createSprite(imageSheet, sequenceData, mainBodySprite.x + 66, mainBodySprite.y + 36, "analFin")
local softRaySprite = createSprite(imageSheet, sequenceData, mainBodySprite.x + 66, mainBodySprite.y - 21, "softRay")
local topFinSprite = createSprite(imageSheet, sequenceData, mainBodySprite.x + 36, mainBodySprite.y - 33, "topFin")

-- Create a group for the sliders
local sliderGroup = display.newGroup()

-- Function to update the sprite display based on slider value changes
local function updateDisplay(part, frameIndex)
    if part and frameIndex > 0 then
        part:setFrame(frameIndex) -- Set the sprite to the specific frame
        part:pause()              -- Pause to show the current frame without playing
    end
end

-- Function to handle slider value changes and update corresponding sprite frames
local function onSliderValueChange(event)
    local slider = event.target
    local value = slider.value -- Get the slider value (0-100)

    -- Define the maximum frame index for each slider
    local maxFrames = {
        mouthSlider = 4,
        caudalFinSlider = 5,
        pelvicFinSlider = 3,
        analFinSlider = 2,
        softRaySlider = 3,
        topFinSlider = 1,
        rearFinSlider = 1
    }

    -- Calculate the frame index based on slider value and maximum frames
    local maxFrameValue = maxFrames[slider.id]
    local frameIndex = math.floor((value / 100) * (maxFrameValue - 1)) + 1
    frameIndex = math.max(1, math.min(frameIndex, maxFrameValue)) -- Ensure frameIndex is valid

    -- Update the sprite display based on the slider's ID
    if slider.id == "mouthSlider" then
        updateDisplay(mouthSprite, frameIndex)
    elseif slider.id == "caudalFinSlider" then
        updateDisplay(caudalFinSprite, frameIndex)
    elseif slider.id == "pelvicFinSlider" then
        updateDisplay(pelvicFinSprite, frameIndex)
    elseif slider.id == "analFinSlider" then
        updateDisplay(analFinSprite, frameIndex)
    elseif slider.id == "softRaySlider" then
        updateDisplay(softRaySprite, frameIndex)
    elseif slider.id == "topFinSlider" then
        updateDisplay(topFinSprite, frameIndex)
    end
end

-- Function to create a slider with a label
local function createSlider(id, labelText, x, y, maxFrameValue)
    -- Create a slider with specified dimensions and attach a listener
    local slider = widget.newSlider({
        left = x,
        top = y,
        width = 250,  -- Width of the slider
        value = 0,    -- Initial value of the slider (0-100)
        listener = onSliderValueChange -- Attach the listener for value changes
    })
    slider.id = id -- Assign an ID to the slider
    sliderGroup:insert(slider) -- Add the slider to the slider group

    -- Create a label for the slider
    local label = display.newText({
        text = labelText,
        x = x - 50,  -- Position label to the left of the slider
        y = y + 10,
        font = native.systemFont,
        fontSize = 16
    })
    label:setFillColor(1, 1, 1) -- Set label color to white
    sliderGroup:insert(label) -- Add the label to the slider group
end

-- Position variables for placing sliders
local sliderLeft = display.contentWidth - 220  -- X position for sliders
local sliderStartTop = display.contentHeight - 150 -- Starting Y position for sliders
local sliderSpacing = 30 -- Space between each slider vertically

-- Create sliders for each body part
createSlider("mouthSlider", "Mouth", sliderLeft, sliderStartTop, 4)
createSlider("caudalFinSlider", "Caudal Fin", sliderLeft, sliderStartTop + sliderSpacing, 5)
createSlider("pelvicFinSlider", "Pelvic Fin", sliderLeft, sliderStartTop + sliderSpacing * 2, 3)
createSlider("analFinSlider", "Anal Fin", sliderLeft, sliderStartTop + sliderSpacing * 3, 2)
createSlider("softRaySlider", "Soft Ray", sliderLeft, sliderStartTop + sliderSpacing * 4, 3)

-- Initially hide the sliders as touch mode is active by default
sliderGroup.isVisible = false

-- Function to reset all sprites to frame 1
local function resetAllSpritesToFrame1()
    for _, sprite in ipairs(spriteGroup) do
        sprite:setFrame(1)
        sprite:pause()  -- Pause to ensure the sprite displays frame 1
    end
end

-- Handle press events for the radio buttons to switch between touch and slider modes
local function onSwitchPress(event)
    local switch = event.target

    -- Reset frames and toggle visibility of sliders based on the selected mode
    if switch.id == "TouchRadioButton" and switch.isOn then
        isTouchEnabled = true
        sliderGroup.isVisible = false -- Hide sliders
        resetAllSpritesToFrame1()      -- Reset sprites for touch mode
    elseif switch.id == "SliderRadioButton" and switch.isOn then
        isTouchEnabled = false
        sliderGroup.isVisible = true -- Show sliders
        resetAllSpritesToFrame1()     -- Reset sprites for slider mode
    end
end

-- Create a group for radio buttons
local radioGroup = display.newGroup()

-- Function to create a radio button with label
local function createRadioButton(id, labelText, x, y, initialState)
    -- Create a radio button
    local radioButton = widget.newSwitch({
        left = x,
        top = y,
        style = "radio",
        id = id,
        initialSwitchState = initialState or false,  -- Set initial state
        onPress = onSwitchPress -- Attach press event listener
    })
    radioGroup:insert(radioButton) -- Add the button to the radio group

    -- Create a label for the radio button
    local label = display.newText({
        text = labelText,
        x = x + 70,  -- Position label to the right of the button
        y = y + 15,
        font = native.systemFont,
        fontSize = 16
    })
    label:setFillColor(1, 1, 1) -- Set label color to white
    radioGroup:insert(label) -- Add the label to the radio group
end

-- Get the screen width and height
local screenWidth = display.contentWidth
local screenHeight = display.contentHeight

-- Position variables for the radio buttons in the bottom-left corner
local buttonLeft = -10
local buttonTop = screenHeight - 130

-- Create a hollow rounded rectangle around the radio buttons
local background = display.newRoundedRect(
    buttonLeft + 70,          -- Center X
    buttonTop + 40,           -- Center Y
    150,                      -- Width
    100,                      -- Height
    12                        -- Corner radius
)
background:setFillColor(0, 0, 0, 0)         -- Transparent fill
background.strokeWidth = 2
background:setStrokeColor(0.3, 0.6, 0.9)    -- Light blue outline

-- Create "Touch" and "Slider" radio buttons, defaulting to "Touch"
createRadioButton("TouchRadioButton", "Touch", buttonLeft, buttonTop, true)
createRadioButton("SliderRadioButton", "Slider", buttonLeft, buttonTop + 50, false)

-- Place the rounded rectangle behind the radio group
background:toBack()

-- Define the touch event handler for sprites
local function onSpriteTouch(event)
    if not isTouchEnabled then
        return true -- Ignore touches when sliders are active
    end

    if event.phase == "ended" then
        local targetSprite = event.target
        if targetSprite.touchCount == nil then
            targetSprite.touchCount = 0
        end
        targetSprite.touchCount = (targetSprite.touchCount + 1) % 2 -- Toggle between 0 and 1
        
        if targetSprite.touchCount == 1 then
            targetSprite:setSequence(targetSprite.sequenceNormal)
        else
            targetSprite:setSequence(targetSprite.sequenceReverse)
        end
        
        targetSprite:play()

        -- Play the sound effect on touch
        audio.play(sound)  -- Play the touch sound
    end
    return true
end

-- Assign touch listeners and sequences for each sprite
mainBodySprite.sequenceNormal = "mainBody"
mainBodySprite.sequenceReverse = "mainBody"  -- No reverse for mainBody, or you could define one
mainBodySprite:addEventListener("touch", onSpriteTouch)

mouthSprite.sequenceNormal = "mouth"
mouthSprite.sequenceReverse = "mouthRev"
mouthSprite:addEventListener("touch", onSpriteTouch)

caudalFinSprite.sequenceNormal = "caudalFin"
caudalFinSprite.sequenceReverse = "caudalFinRev"
caudalFinSprite:addEventListener("touch", onSpriteTouch)

pelvicFinSprite.sequenceNormal = "pelvicFin"
pelvicFinSprite.sequenceReverse = "pelvicFinRev"
pelvicFinSprite:addEventListener("touch", onSpriteTouch)

analFinSprite.sequenceNormal = "analFin"
analFinSprite.sequenceReverse = "analFinRev"
analFinSprite:addEventListener("touch", onSpriteTouch)

softRaySprite.sequenceNormal = "softRay"
softRaySprite.sequenceReverse = "softRayRev"
softRaySprite:addEventListener("touch", onSpriteTouch)

topFinSprite.sequenceNormal = "topFin"
topFinSprite.sequenceReverse = "topFin"  -- No reverse for topFin, or you could define one
topFinSprite:addEventListener("touch", onSpriteTouch)

-- Function to move the spriteGroup randomly within the screen limits
local function moveSpriteGroup()
    -- Calculate new random position ensuring the whole spriteGroup stays within the screen
    local groupHalfWidth = spriteGroup.contentWidth * 0.5
    local groupHalfHeight = spriteGroup.contentHeight * 0.5
    local minX = groupHalfWidth
    local maxX = display.contentWidth - groupHalfWidth
    local minY = groupHalfHeight
    local maxY = display.contentHeight - groupHalfHeight

    local newX = math.random(minX, maxX)
    local newY = math.random(minY, maxY)

    -- Flip the spriteGroup based on movement direction
    if newX < spriteGroup.x then
        spriteGroup.xScale = 1 -- Normal orientation when moving left
    else
        spriteGroup.xScale = -1 -- Flip horizontally when moving right
    end

    -- Move the spriteGroup smoothly
    transition.moveTo(spriteGroup, {x = newX, y = newY, time = 3000, onComplete = moveSpriteGroup})
end

-- Start the random movement
moveSpriteGroup()