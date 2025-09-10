<!DOCTYPE html>

<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sound Collage Sequencer</title>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/tone/14.8.49/Tone.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jszip/3.10.1/jszip.min.js"></script>
    <meta http-equiv="Cache-Control" content="no-cache, no-store, must-revalidate">
    <meta http-equiv="Pragma" content="no-cache">
    <meta http-equiv="Expires" content="0">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            background: linear-gradient(135deg, #e6f3ff, #f0f8ff, #f5f5f5);
            color: #333;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
            min-height: 100vh;
            overflow-x: hidden;
            -webkit-user-select: none;
            user-select: none;
        }

        .container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 20px;
            background: white;
            border: 3px ridge #999;
            margin-top: 20px;
            margin-bottom: 20px;
            box-shadow: 5px 5px 0px #ccc;
        }

        .header {
            text-align: center;
            margin-bottom: 25px;
            background: linear-gradient(90deg, #ddd, #eee);
            padding: 15px;
            border: 3px outset #ccc;
        }

        .title {
            font-size: 2.2em;
            color: #333;
            text-shadow: 2px 2px 0px #999;
            font-weight: bold;
            font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
        }

        .drop-zone {
            border: 3px dashed #666;
            background: #f8f8f8;
            padding: 30px;
            text-align: center;
            margin-bottom: 25px;
            font-weight: bold;
            color: #333;
            font-size: 15px;
            transition: all 0.3s ease;
            cursor: pointer;
        }

        .drop-zone:hover {
            background: #e8e8e8;
            border-color: #333;
        }

        .drop-zone.dragover {
            background: #d8d8d8;
            border-color: #000;
            transform: scale(1.02);
        }

        .drop-zone.disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }

        .sequencer-section {
            background: #f0f0f0;
            border: 3px inset #ccc;
            padding: 15px;
            margin-bottom: 20px;
        }

        .sequencer-controls {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 15px;
            margin-bottom: 15px;
            flex-wrap: wrap;
            background: #ddd;
            padding: 12px;
            border: 3px outset #ccc;
        }

        .bpm-control {
            display: flex;
            align-items: center;
            gap: 8px;
            color: #333;
            font-weight: bold;
        }

        .bpm-input {
            width: 70px;
            padding: 6px;
            border: 2px inset #ccc;
            background: white;
            color: #333;
            text-align: center;
            font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, monospace;
            font-size: 14px;
            font-weight: bold;
        }

        .bpm-input:focus {
            outline: 2px solid #4a90e2;
            outline-offset: 2px;
        }

        .length-control {
            display: flex;
            align-items: center;
            gap: 8px;
            color: #333;
            font-weight: bold;
            background: #f0f0f0;
            padding: 8px;
            border: 2px inset #ccc;
        }

        .sequencer-table-wrapper {
            overflow-x: auto;
            overflow-y: auto;
            border: 2px inset #999;
            background: #666;
            max-height: 500px;
            width: 100%;
            scroll-behavior: smooth;
        }

        .sequencer-table {
            border-collapse: separate;
            border-spacing: 2px;
            background: #666;
            padding: 6px;
            table-layout: fixed;
            width: calc(202px + var(--step-count) * 42px);
        }

        .sequencer-table td, .sequencer-table th {
            padding: 0;
            height: 28px;
            text-align: center;
            overflow: hidden;
        }

        .col-dl { 
            width: 22px !important; 
            min-width: 22px !important;
            max-width: 22px !important;
        }
        .col-track { 
            width: 90px !important; 
            min-width: 90px !important;
            max-width: 90px !important;
        }
        .col-pitch { 
            width: 45px !important; 
            min-width: 45px !important;
            max-width: 45px !important;
        }
        .col-pan { 
            width: 45px !important; 
            min-width: 45px !important;
            max-width: 45px !important;
        }
        .col-step { 
            width: 40px !important; 
            min-width: 40px !important;
            max-width: 40px !important;
        }

        .header-label {
            background: #bbb;
            border: 2px outset #ccc;
            font-size: 8px;
            font-weight: bold;
            color: #333;
            height: 28px;
            display: flex;
            align-items: center;
            justify-content: center;
            width: 100%;
            box-sizing: border-box;
            font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
        }

        .track-label {
            background: #ddd;
            border: 2px outset #ccc;
            font-size: 8px;
            font-weight: bold;
            color: #333;
            height: 28px;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: default;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
            width: 100%;
            box-sizing: border-box;
            padding: 0 2px;
            font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, monospace;
        }

        .track-label.clickable {
            cursor: pointer;
            transition: all 0.1s ease;
        }

        .track-label.clickable:hover {
            background: #bbb;
            transform: scale(0.98);
        }

        .track-label.clickable:active {
            border: 2px inset #ccc;
        }

        .step-button {
            border: 2px outset #ccc;
            background: #e0e0e0;
            cursor: pointer;
            width: 100%;
            height: 28px;
            padding: 0;
            margin: 0;
            transition: all 0.1s ease;
            box-sizing: border-box;
        }

        .step-button:hover {
            background: #bbb;
            border: 2px outset #bbb;
        }

        .step-button.active {
            background: #4a90e2;
            border: 2px inset #4a90e2;
        }

        .step-button.pitch-high {
            background: #ff6b47;
            border: 2px inset #ff6b47;
        }

        .step-button.pitch-low {
            background: #9b59b6;
            border: 2px inset #9b59b6;
        }

        .step-button.current {
            border: 3px solid #ff6b47;
            box-shadow: 0 0 8px #ff6b47;
            animation: pulse-current 0.5s ease-in-out;
        }

        @keyframes pulse-current {
            0% { transform: scale(1); }
            50% { transform: scale(1.1); }
            100% { transform: scale(1); }
        }

        .octave-button {
            background: linear-gradient(180deg, #ff6b47, #e55a37);
            border: 2px outset #ff6b47;
            color: white;
            cursor: pointer;
            font-size: 10px;
            font-weight: bold;
            font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
            width: 100%;
            height: 28px;
            padding: 0;
            margin: 0;
            transition: all 0.1s ease;
            box-sizing: border-box;
        }

        .octave-button:hover {
            background: linear-gradient(180deg, #ff7b57, #f56a47);
            border: 2px outset #ff7b57;
        }

        .octave-button.active {
            background: linear-gradient(180deg, #4a90e2, #3a80d2);
            border: 2px inset #4a90e2;
        }

        .octave-button.down {
            background: linear-gradient(180deg, #e24a90, #d23a80);
            border: 2px inset #e24a90;
        }

        .pitch-control-container {
            background: #ddd;
            border: 2px outset #ccc;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 1px;
            height: 28px;
            width: 100%;
            box-sizing: border-box;
        }

        .chromatic-slider, .pan-slider {
            width: 40px;
            height: 10px;
            -webkit-appearance: none;
            appearance: none;
            border: 1px inset #999;
            outline: none;
            cursor: pointer;
            margin: 1px 0;
        }

        .chromatic-slider {
            background: linear-gradient(90deg, #27ae60, #f39c12);
        }

        .pan-slider {
            background: linear-gradient(90deg, #e74c3c, #f0f0f0 50%, #3498db);
        }

        .chromatic-slider::-webkit-slider-thumb,
        .pan-slider::-webkit-slider-thumb {
            -webkit-appearance: none;
            appearance: none;
            width: 8px;
            height: 10px;
            background: #4a90e2;
            cursor: pointer;
            border: 1px outset #4a90e2;
        }

        .chromatic-slider::-moz-range-thumb,
        .pan-slider::-moz-range-thumb {
            width: 8px;
            height: 10px;
            background: #4a90e2;
            cursor: pointer;
            border: 1px outset #4a90e2;
            border-radius: 0;
        }

        .pan-slider::-webkit-slider-thumb {
            background: #666;
            border: 1px outset #666;
        }

        .pan-slider::-moz-range-thumb {
            background: #666;
            border: 1px outset #666;
        }

        .pitch-value-display {
            font-size: 7px;
            font-weight: bold;
            color: #333;
            line-height: 1;
            margin: 0;
            font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, monospace;
        }

        .download-btn, .download-all-btn {
            color: white;
            cursor: pointer;
            font-size: 10px;
            font-weight: bold;
            width: 100%;
            height: 28px;
            padding: 0;
            margin: 0;
            transition: all 0.1s ease;
            border: 2px outset;
            box-sizing: border-box;
            font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
        }

        .download-btn {
            background: linear-gradient(180deg, #27ae60, #229954);
            border-color: #27ae60;
        }

        .download-btn:hover {
            background: linear-gradient(180deg, #2ecc71, #27ae60);
            border-color: #2ecc71;
        }

        .download-all-btn {
            background: linear-gradient(180deg, #2980b9, #21618c);
            border-color: #2980b9;
            font-size: 8px;
        }

        .download-all-btn:hover {
            background: linear-gradient(180deg, #3498db, #2980b9);
            border-color: #3498db;
        }

        .download-btn:active, .download-all-btn:active {
            border: 2px inset;
            transform: scale(0.98);
        }

        .download-btn:disabled, .download-all-btn:disabled {
            background: #999;
            cursor: not-allowed;
            opacity: 0.6;
        }

        .controls {
            display: grid;
            grid-template-columns: 1fr;
            gap: 15px;
            margin-bottom: 25px;
        }

        .control-panel {
            background: #f8f8f8;
            border: 3px ridge #ccc;
            padding: 15px;
        }

        .control-panel h3 {
            color: #333;
            margin-bottom: 12px;
            font-size: 1.2em;
            font-weight: bold;
            text-decoration: underline;
            font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
        }

        .button {
            background: linear-gradient(180deg, #e0e0e0, #c0c0c0);
            border: 3px outset #ccc;
            color: #333;
            padding: 10px 20px;
            cursor: pointer;
            font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
            font-size: 13px;
            font-weight: bold;
            margin: 4px;
            transition: all 0.1s ease;
        }

        .button:hover:not(:disabled) {
            background: linear-gradient(180deg, #d0d0d0, #b0b0b0);
            border: 3px outset #bbb;
        }

        .button:active:not(:disabled) {
            border: 3px inset #ccc;
            transform: scale(0.98);
        }

        .button.active {
            background: linear-gradient(180deg, #4a90e2, #3a80d2);
            border: 3px inset #4a90e2;
            color: white;
        }

        .button.metronome-active {
            background: linear-gradient(180deg, #8e44ad, #7e34ad);
            border: 3px inset #8e44ad;
            color: white;
        }
        
        .button.recording {
            background: linear-gradient(180deg, #e74c3c, #c0392b) !important;
            border: 3px inset #e74c3c !important;
            color: white !important;
            animation: pulse 1s infinite;
        }

        @keyframes pulse {
            0% { opacity: 1; }
            50% { opacity: 0.7; }
            100% { opacity: 1; }
        }

        .button:disabled {
            background: #999;
            cursor: not-allowed;
            opacity: 0.6;
        }

        .slider-container {
            margin: 12px 0;
            background: #ffffff;
            padding: 8px;
            border: 2px inset #ddd;
        }

        .slider-label {
            display: block;
            margin-bottom: 6px;
            color: #333;
            font-size: 13px;
            font-weight: bold;
            font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
        }

        .slider {
            width: 100%;
            -webkit-appearance: none;
            appearance: none;
            height: 16px;
            border: 2px inset #ccc;
            background: linear-gradient(90deg, #f0f0f0, #e0e0e0);
            outline: none;
            cursor: pointer;
        }

        .slider:focus {
            outline: 2px solid #4a90e2;
            outline-offset: 2px;
        }

        .slider::-webkit-slider-thumb {
            -webkit-appearance: none;
            appearance: none;
            width: 20px;
            height: 20px;
            background: #4a90e2;
            cursor: pointer;
            border: 2px outset #4a90e2;
            transition: all 0.1s ease;
        }

        .slider::-webkit-slider-thumb:hover {
            transform: scale(1.1);
        }

        .slider::-webkit-slider-thumb:active {
            border: 2px inset #4a90e2;
        }

        .slider::-moz-range-thumb {
            width: 20px;
            height: 20px;
            background: #4a90e2;
            cursor: pointer;
            border: 2px outset #4a90e2;
            border-radius: 0;
            transition: all 0.1s ease;
        }

        .slider::-moz-range-thumb:hover {
            transform: scale(1.1);
        }

        .slider::-moz-range-thumb:active {
            border: 2px inset #4a90e2;
        }

        .status {
            text-align: center;
            margin: 15px 0;
            color: #333;
            font-size: 1em;
            font-weight: bold;
            background: #f0f0f0;
            padding: 8px;
            border: 3px outset #ddd;
            transition: all 0.3s ease;
            min-height: 40px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
        }

        .status.error {
            background: #ffeaea;
            border-color: #ff6b6b;
            color: #d63031;
            animation: shake 0.5s;
        }

        @keyframes shake {
            0%, 100% { transform: translateX(0); }
            25% { transform: translateX(-5px); }
            75% { transform: translateX(5px); }
        }

        .status.success {
            background: #eafaf1;
            border-color: #00b894;
            color: #00b894;
        }

        .status.loading {
            background: #fff3cd;
            border-color: #ffeaa7;
            color: #e17055;
        }

        input[type="file"] {
            display: none;
        }

        .file-label {
            display: inline-block;
            background: linear-gradient(180deg, #4a90e2, #3a80d2);
            color: white;
            padding: 12px 20px;
            cursor: pointer;
            font-weight: bold;
            border: 3px outset #4a90e2;
            font-size: 15px;
            transition: all 0.1s ease;
            font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
        }

        .file-label:hover {
            background: linear-gradient(180deg, #5ba0f2, #4a90e2);
            border: 3px outset #5ba0f2;
        }

        .file-label:active {
            border: 3px inset #4a90e2;
            transform: scale(0.98);
        }

        .pattern-controls {
            display: flex;
            justify-content: center;
            gap: 12px;
            margin-top: 12px;
            flex-wrap: wrap;
            background: #e0e0e0;
            padding: 12px;
            border: 3px ridge #ccc;
            min-height: 50px;
        }

        .pattern-btn {
            background: linear-gradient(180deg, #f0f0f0, #d0d0d0);
            border: 3px outset #ccc;
            color: #333;
            padding: 8px 16px;
            cursor: pointer;
            font-size: 13px;
            font-weight: bold;
            font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
            transition: all 0.1s ease;
        }

        .pattern-btn:hover:not(:disabled) {
            background: linear-gradient(180deg, #e0e0e0, #c0c0c0);
            border: 3px outset #bbb;
        }

        .pattern-btn:active {
            border: 3px inset #ccc;
            transform: scale(0.98);
        }

        .pattern-btn:disabled {
            background: #999;
            cursor: not-allowed;
            opacity: 0.6;
        }

        .loading-indicator {
            display: none;
            position: fixed;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            background: rgba(0, 0, 0, 0.9);
            color: white;
            padding: 30px 40px;
            border-radius: 10px;
            z-index: 10000;
            font-weight: bold;
            box-shadow: 0 0 20px rgba(0, 0, 0, 0.5);
            font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
        }

        .loading-indicator.show {
            display: block;
        }

        .loading-indicator .spinner {
            border: 3px solid #f3f3f3;
            border-top: 3px solid #4a90e2;
            border-radius: 50%;
            width: 30px;
            height: 30px;
            animation: spin 1s linear infinite;
            margin: 0 auto 15px;
        }

        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }

        /* Performance warning */
        .performance-warning {
            display: none;
            background: #ff6b47;
            color: white;
            padding: 8px;
            text-align: center;
            font-size: 12px;
            margin-bottom: 10px;
            border-radius: 4px;
            font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
        }

        .performance-warning.show {
            display: block;
        }

        /* Accessibility improvements */
        @media (prefers-reduced-motion: reduce) {
            * {
                animation-duration: 0.01ms !important;
                animation-iteration-count: 1 !important;
                transition-duration: 0.01ms !important;
            }
        }

        /* Responsive adjustments */
        @media (max-width: 768px) {
            .container {
                padding: 10px;
                margin-top: 10px;
                margin-bottom: 10px;
            }
            
            .sequencer-controls {
                gap: 8px;
                padding: 8px;
            }
            
            .pattern-controls {
                gap: 6px;
                padding: 8px;
            }
            
            .pattern-btn {
                padding: 6px 12px;
                font-size: 11px;
            }
        }
    </style>
</head>
<body>
    <div class="loading-indicator" id="loadingIndicator">
        <div class="spinner"></div>
        <div id="loadingText">Loading...</div>
    </div>

    <div class="performance-warning" id="performanceWarning">
        Performance may be degraded. Consider reducing the number of tracks or closing other applications.
    </div>

    <div class="container">
        <div class="header">
            <h1 class="title">SOUND COLLAGE MAKER</h1>
        </div>

        <div class="drop-zone" id="dropZone">
            <p>Drop WAV or AIFF files here</p>
            <label for="fileInput" class="file-label">Select Files</label>
            <input type="file" id="fileInput" accept=".wav,.aiff,.aif" multiple>
        </div>

        <div class="status" id="status">Click anywhere to start audio system, then load files</div>

        <div class="sequencer-section">
            <div class="sequencer-controls">
                <div class="slider-container" style="background: white; border: 2px inset #ccc; padding: 8px; margin: 4px;">
                    <label class="slider-label" style="color: #333; font-size: 11px; font-weight: bold;">Min Sample Length (ms)</label>
                    <input type="range" class="slider" id="minSampleLength" min="10" max="500" value="50" style="height: 14px;">
                    <span id="minSampleLengthValue" style="color: #333; font-weight: bold; font-size: 11px;">50ms</span>
                </div>

                <div class="slider-container" style="background: white; border: 2px inset #ccc; padding: 8px; margin: 4px;">
                    <label class="slider-label" style="color: #333; font-size: 11px; font-weight: bold;">Max Sample Length (ms)</label>
                    <input type="range" class="slider" id="maxSampleLength" min="100" max="2000" value="500" style="height: 14px;">
                    <span id="maxSampleLengthValue" style="color: #333; font-weight: bold; font-size: 11px;">500ms</span>
                </div>

                <button class="button" id="playBtn">▶ PLAY</button>
                <button class="button" id="stopBtn">■ STOP</button>
                <button class="button" id="randomBtn">🎲 NEW SAMPLES</button>
                <button class="button" id="metronomeBtn">🔊 METRONOME</button>
                <button class="button" id="recordBtn">🔴 RECORD</button>
                
                <div class="bpm-control">
                    <label>BPM:</label>
                    <input type="number" class="bpm-input" id="bpmInput" value="60" min="10" max="999">
                </div>
                
                <div class="length-control">
                    <label>LENGTH: 1-</label>
                    <input type="number" class="bpm-input" id="lengthInput" value="16" min="2" max="64" style="width: 50px;">
                </div>
            </div>

            <div class="sequencer-table-wrapper">
                <table class="sequencer-table" id="sequencerTable">
                    <!-- Sequencer table will be generated dynamically -->
                </table>
            </div>

            <div class="pattern-controls">
                <button class="pattern-btn" data-action="clearPattern">CLEAR</button>
                <button class="pattern-btn" data-action="allClearPattern">ALL CLEAR</button>
                <button class="pattern-btn" data-action="pitchClearPattern">PITCH CLEAR</button>
                <button class="pattern-btn" data-action="panClearPattern">PAN CLEAR</button>
                <button class="pattern-btn" data-action="shiftPatternLeft">← LEFT</button>
                <button class="pattern-btn" data-action="shiftPatternRight">RIGHT →</button>
                <button class="pattern-btn" data-action="shiftPatternUp">↑ UP</button>
                <button class="pattern-btn" data-action="shiftPatternDown">DOWN ↓</button>
                <button class="pattern-btn" data-action="randomPattern">RANDOM</button>
            </div>
        </div>

        <div class="controls">
            <div class="control-panel">
                <h3>Sample Settings</h3>
                <div class="slider-container">
                    <label class="slider-label">Random Start Position</label>
                    <input type="range" class="slider" id="randomStart" min="0" max="1" value="0" step="0.01">
                    <span id="randomStartValue">0</span>
                </div>

                <div class="slider-container">
                    <label class="slider-label">Polyphony</label>
                    <input type="range" class="slider" id="polyphony" min="1" max="8" value="1">
                    <span id="polyphonyValue">1</span>
                </div>

                <div class="slider-container">
                    <label class="slider-label">Volume</label>
                    <input type="range" class="slider" id="volume" min="0" max="1" value="0.7" step="0.01">
                    <span id="volumeValue">0.7</span>
                </div>

                <div class="slider-container">
                    <label class="slider-label">Metronome Volume</label>
                    <input type="range" class="slider" id="metronomeVolume" min="0" max="1" value="0.5" step="0.01">
                    <span id="metronomeVolumeValue">0.5</span>
                </div>
            </div>
        </div>
    </div>

    <script>
        'use strict';

        class SoundCollageSequencer {
            constructor() {
                this.state = {
                    isInitialized: false,
                    isDestroying: false,
                    isPlaying: false,
                    isRecording: false,
                    isLoading: false,
                    audioStarted: false,
                    metronomeEnabled: false,
                    isUpdatingUI: false,
                    isDragging: false,
                    lastErrorTime: 0,
                    errorCount: 0
                };
                
                this.config = {
                    maxFileSize: 200 * 1024 * 1024, // 200MB
                    minFileSize: 100, // 100 bytes
                    maxFiles: 50,
                    maxSequencerLength: 64,
                    minSequencerLength: 2,
                    maxBPM: 999,
                    minBPM: 10,
                    updateThrottle: 16, // 60fps
                    cleanupInterval: 1000,
                    errorThreshold: 5,
                    errorResetTime: 30000, // 30 seconds
                    performanceWarningThreshold: 50 // 50ms frame time
                };
                
                this.audioFiles = [];
                this.samples = [];
                
                this.activePlayers = new Map();
                this.playerCleanupQueue = [];
                this.playerIdCounter = 0;
                this.cleanupInProgress = false;
                
                this.effects = {};
                this.panNodes = [];
                
                // Metronome
                this.metronome = null;
                this.metronomeSequence = null;
                
                this.currentStep = 0;
                this.sequencerLength = 16;
                this.bpm = 60;
                this.sequence = null;
                
                // Initialize with diagonal pattern
                this.pattern = this.createDiagonalPattern();
                this.pitchPattern = this.createPatternArray(this.sequencerLength);
                this.chromaticPitch = Array(16).fill(0);
                this.octaveSteps = Array(this.sequencerLength).fill(0);
                this.panValues = Array(16).fill(0);
                this.masterPitch = 0;
                
                this.mediaRecorder = null;
                this.recordedChunks = [];
                this.recordDestination = null;
                
                this.pendingUIUpdates = new Set();
                this.lastCleanup = 0;
                this.lastFrameTime = 0;
                
                this.eventListeners = new Map();
                this.boundEventHandlers = new Map();
                
                this.errorRecoveryAttempts = 0;
                this.maxErrorRecoveryAttempts = 3;
                
                // Performance monitoring
                this.performanceMetrics = {
                    lastFrameTime: 0,
                    frameCount: 0,
                    fps: 0,
                    slowFrames: 0
                };
                
                // Bind methods that need consistent context
                this.handlePatternButtonClick = this.handlePatternButtonClick.bind(this);
                this.monitorPerformance = this.monitorPerformance.bind(this);
                
                this.init();
            }

            // === Utility Methods ===
            createPatternArray(length) {
                const validLength = Math.max(this.config.minSequencerLength, Math.min(this.config.maxSequencerLength, length));
                return Array(16).fill().map(() => Array(validLength).fill(false));
            }

            createDiagonalPattern() {
                const pattern = this.createPatternArray(this.sequencerLength);
                const maxSteps = Math.min(16, this.sequencerLength);
                for (let i = 0; i < maxSteps; i++) {
                    if (pattern[i] && pattern[i][i] !== undefined) {
                        pattern[i][i] = true;
                    }
                }
                return pattern;
            }

            safelyGetElement(id) {
                try {
                    const element = document.getElementById(id);
                    return element;
                } catch (error) {
                    return null;
                }
            }

            updateStatus(message, type = 'normal', duration = 0) {
                if (this.state.isDestroying) return;
                
                const statusElement = this.safelyGetElement('status');
                if (statusElement) {
                    requestAnimationFrame(() => {
                        statusElement.textContent = message;
                        statusElement.className = 'status';
                        if (type !== 'normal') {
                            statusElement.classList.add(type);
                        }
                        
                        // Auto-clear status after duration
                        if (duration > 0) {
                            setTimeout(() => {
                                if (statusElement.classList.contains(type)) {
                                    statusElement.classList.remove(type);
                                }
                            }, duration);
                        }
                    });
                }
                
                // Log errors
                if (type === 'error') {
                    this.trackError();
                }
            }

            trackError() {
                const now = Date.now();
                if (now - this.state.lastErrorTime > this.config.errorResetTime) {
                    this.state.errorCount = 0;
                }
                this.state.errorCount++;
                this.state.lastErrorTime = now;
                
                if (this.state.errorCount >= this.config.errorThreshold) {
                    this.showPerformanceWarning('Multiple errors detected. Application may be unstable.');
                }
            }

            showLoading(show = true, text = 'Loading...') {
                const indicator = this.safelyGetElement('loadingIndicator');
                const loadingText = this.safelyGetElement('loadingText');
                
                if (indicator) {
                    requestAnimationFrame(() => {
                        indicator.classList.toggle('show', show);
                        if (loadingText && text) {
                            loadingText.textContent = text;
                        }
                    });
                }
                this.state.isLoading = show;
            }

            showPerformanceWarning(message) {
                const warning = this.safelyGetElement('performanceWarning');
                if (warning) {
                    warning.textContent = message;
                    warning.classList.add('show');
                    setTimeout(() => {
                        warning.classList.remove('show');
                    }, 5000);
                }
            }

            async recoverFromError(error, context) {
                if (this.errorRecoveryAttempts >= this.maxErrorRecoveryAttempts) {
                    this.updateStatus('Critical error - please reload page', 'error');
                    this.showPerformanceWarning('Critical error. Please reload the page.');
                    return false;
                }
                
                this.errorRecoveryAttempts++;
                
                try {
                    await this.stopSequencer();
                    
                    switch (context) {
                        case 'audio':
                            await this.reinitializeAudio();
                            break;
                        case 'playback':
                            this.cleanupPlayers();
                            break;
                        case 'ui':
                            this.refreshUI();
                            break;
                        case 'file':
                            this.audioFiles = [];
                            this.samples = [];
                            this.refreshUI();
                            break;
                        default:
                            await this.softReset();
                    }
                    
                    this.updateStatus('Recovered from error', 'success', 3000);
                    setTimeout(() => {
                        this.errorRecoveryAttempts = Math.max(0, this.errorRecoveryAttempts - 1);
                    }, 30000);
                    return true;
                } catch (recoveryError) {
                    return false;
                }
            }

            async softReset() {
                try {
                    await this.stopSequencer();
                    this.cleanupPlayers();
                    if (this.state.audioStarted) {
                        await this.setupAudio();
                    }
                    this.refreshUI();
                    this.state.errorCount = 0;
                } catch (error) {
                    // Ignore errors during soft reset
                }
            }

            refreshUI() {
                if (this.state.isDestroying) return;
                
                try {
                    this.createSequencerTable();
                    this.updatePatternDisplay();
                    this.updateAllControls();
                } catch (error) {
                    // Ignore UI refresh errors
                }
            }

            // === Performance Monitoring ===
            monitorPerformance() {
                const now = performance.now();
                const frameTime = now - this.performanceMetrics.lastFrameTime;
                
                if (frameTime > this.config.performanceWarningThreshold) {
                    this.performanceMetrics.slowFrames++;
                    
                    if (this.performanceMetrics.slowFrames > 10) {
                        this.showPerformanceWarning('Performance degraded. Consider reducing polyphony or track count.');
                        this.performanceMetrics.slowFrames = 0;
                    }
                }
                
                this.performanceMetrics.lastFrameTime = now;
                this.performanceMetrics.frameCount++;
                
                // Calculate FPS every second
                if (this.performanceMetrics.frameCount % 60 === 0) {
                    const elapsed = now - (this.performanceMetrics.fpsStartTime || now);
                    this.performanceMetrics.fps = Math.round(60000 / elapsed);
                    this.performanceMetrics.fpsStartTime = now;
                }
                
                if (!this.state.isDestroying) {
                    requestAnimationFrame(this.monitorPerformance);
                }
            }

            // === Initialization ===
            async init() {
                try {
                    this.updateStatus('Initializing...', 'loading');
                    
                    // Check browser compatibility
                    if (!this.checkBrowserCompatibility()) {
                        throw new Error('Browser not supported. Please use a modern browser.');
                    }
                    
                    // Setup UI first
                    this.setupUI();
                    this.createSequencerTable();
                    this.updatePatternDisplay();
                    
                    // Setup audio activation
                    this.setupAudioActivation();
                    
                    // Start performance monitoring
                    requestAnimationFrame(this.monitorPerformance);
                    
                    this.state.isInitialized = true;
                    this.errorRecoveryAttempts = 0;
                    
                    this.updateStatus('Click anywhere to start audio system, then load files');
                } catch (error) {
                    this.updateStatus('Initialization failed: ' + error.message, 'error');
                }
            }

            checkBrowserCompatibility() {
                const required = [
                    'AudioContext' in window || 'webkitAudioContext' in window,
                    'Promise' in window,
                    'requestAnimationFrame' in window,
                    'FileReader' in window,
                    'Blob' in window
                ];
                
                return required.every(feature => feature);
            }

            setupAudioActivation() {
                const activateAudio = async (e) => {
                    // Prevent activation from certain elements
                    if (e && e.target && (
                        e.target.id === 'fileInput' ||
                        e.target.classList.contains('pattern-btn') ||
                        e.target.tagName === 'INPUT' ||
                        e.target.tagName === 'BUTTON' ||
                        e.target.tagName === 'LABEL'
                    )) {
                        return;
                    }
                    
                    if (this.state.audioStarted || this.state.isDestroying) return;
                    
                    try {
                        this.showLoading(true, 'Initializing audio system...');
                        await this.setupAudio();
                        this.state.audioStarted = true;
                        this.updateStatus('Audio system ready - Load files to start', 'success', 3000);
                        
                        document.removeEventListener('click', activateAudio);
                        document.removeEventListener('keydown', activateAudio);
                    } catch (error) {
                        this.updateStatus('Audio activation failed: ' + error.message, 'error');
                    } finally {
                        this.showLoading(false);
                    }
                };
                
                document.addEventListener('click', activateAudio);
                document.addEventListener('keydown', activateAudio);
            }

            async setupAudio() {
                try {
                    // Check for Tone.js
                    if (typeof Tone === 'undefined') {
                        throw new Error('Tone.js library not loaded. Please check your internet connection.');
                    }

                    // Initialize or resume audio context
                    const existingContext = Tone.getContext();
                    if (existingContext && existingContext.state === 'running') {
                        // Audio context already running
                    } else {
                        await Tone.start();
                    }
                    
                    const context = Tone.getContext();
                    
                    if (context.state !== 'running') {
                        await context.resume();
                    }

                    // Configure the audio context for explicit stereo support
                    try {
                        // Set destination to stereo mode
                        if (context.destination.channelCount !== undefined) {
                            context.destination.channelCount = 2;
                            context.destination.channelCountMode = 'explicit';
                            context.destination.channelInterpretation = 'speakers';
                        }
                    } catch (error) {
                        // Channel configuration not supported
                    }

                    // Configure transport
                    const transport = Tone.getTransport();
                    transport.bpm.value = this.bpm;
                    transport.timeSignature = 4;
                    transport.swing = 0;
                    transport.swingSubdivision = '16n';
                    
                    // Clean up existing audio nodes
                    this.cleanupAudio();
                    
                    // Create master volume with limiter - ensure stereo preservation
                    this.effects.limiter = new Tone.Limiter(-1);
                    this.effects.volume = new Tone.Volume(-10);
                    
                    // Configure nodes for stereo
                    try {
                        if (this.effects.volume.input) {
                            this.effects.volume.input.channelCount = 2;
                            this.effects.volume.input.channelCountMode = 'explicit';
                        }
                        if (this.effects.limiter.input) {
                            this.effects.limiter.input.channelCount = 2;
                            this.effects.limiter.input.channelCountMode = 'explicit';
                        }
                    } catch (error) {
                        // Channel configuration not supported
                    }
                    
                    // Connect with stereo preservation
                    this.effects.volume.connect(this.effects.limiter);
                    this.effects.limiter.toDestination();
                    
                    // Setup metronome
                    this.setupMetronome();
                    
                    // Create pan nodes
                    this.createPanNodes();
                    
                    // Setup recording
                    this.setupRecording();
                    
                } catch (error) {
                    throw new Error(`Audio setup failed: ${error.message}`);
                }
            }

            // Create proper pan nodes using Tone.js Panner
            createPanNodes() {
                try {
                    this.panNodes = [];
                    
                    for (let i = 0; i < 16; i++) {
                        try {
                            // Create Tone.Panner for proper stereo panning
                            const panner = new Tone.Panner(0);
                            
                            // Configure for stereo preservation
                            try {
                                if (panner.input) {
                                    panner.input.channelCount = 2;
                                    panner.input.channelCountMode = 'explicit';
                                    panner.input.channelInterpretation = 'speakers';
                                }
                            } catch (error) {
                                // Channel configuration not supported
                            }
                            
                            // Connect to master volume
                            panner.connect(this.effects.volume);
                            
                            // Create wrapper object with enhanced functionality
                            const panNode = {
                                panner: panner,
                                trackIndex: i,
                                isValid: true,
                                connect: function(destination) {
                                    this.panner.connect(destination);
                                },
                                disconnect: function() {
                                    try {
                                        this.panner.disconnect();
                                    } catch (error) {
                                        // Ignore disconnect errors
                                    }
                                },
                                dispose: function() {
                                    try {
                                        this.panner.dispose();
                                    } catch (error) {
                                        // Ignore disposal errors
                                    }
                                    this.isValid = false;
                                },
                                setPan: function(value) {
                                    if (!this.isValid) {
                                        return;
                                    }
                                    
                                    try {
                                        // Clamp pan value between -1 and 1
                                        const clampedValue = Math.max(-1, Math.min(1, value));
                                        this.panner.pan.value = clampedValue;
                                    } catch (error) {
                                        // Ignore pan setting errors
                                    }
                                },
                                getPan: function() {
                                    if (!this.isValid) {
                                        return 0;
                                    }
                                    
                                    try {
                                        return this.panner.pan.value;
                                    } catch (error) {
                                        return 0;
                                    }
                                },
                                get input() {
                                    return this.panner;
                                }
                            };
                            
                            this.panNodes.push(panNode);
                            
                        } catch (error) {
                            // Create a fallback node for this track
                            const fallbackNode = {
                                panner: null,
                                trackIndex: i,
                                isValid: false,
                                connect: function() {},
                                disconnect: function() {},
                                dispose: function() { this.isValid = false; },
                                setPan: function() {},
                                getPan: function() { return 0; },
                                input: this.effects.volume
                            };
                            this.panNodes.push(fallbackNode);
                        }
                    }
                    
                } catch (error) {
                    // Create fallback array
                    this.panNodes = [];
                    for (let i = 0; i < 16; i++) {
                        this.panNodes.push({
                            panner: null,
                            trackIndex: i,
                            isValid: false,
                            connect: function() {},
                            disconnect: function() {},
                            dispose: function() {},
                            setPan: function() {},
                            getPan: function() { return 0; },
                            input: this.effects.volume
                        });
                    }
                }
            }

            setupMetronome() {
                try {
                    // Create metronome with envelope for click sound
                    this.metronome = new Tone.Synth({
                        oscillator: {
                            type: "sine"
                        },
                        envelope: {
                            attack: 0.001,
                            decay: 0.1,
                            sustain: 0,
                            release: 0.05
                        }
                    }).toDestination();
                    
                    // Set initial volume
                    const metronomeVolumeSlider = this.safelyGetElement('metronomeVolume');
                    if (metronomeVolumeSlider) {
                        this.updateMetronomeVolume(parseFloat(metronomeVolumeSlider.value));
                    }
                    
                } catch (error) {
                    this.metronome = null;
                }
            }

            setupRecording() {
                try {
                    const context = Tone.getContext();
                    if (context.createMediaStreamDestination && typeof MediaRecorder !== 'undefined') {
                        this.recordDestination = context.createMediaStreamDestination();
                        
                        // Configure for stereo recording
                        this.recordDestination.channelCount = 2;
                        this.recordDestination.channelCountMode = 'explicit';
                        this.recordDestination.channelInterpretation = 'speakers';
                        
                        this.effects.volume.connect(this.recordDestination);
                    } else {
                        this.recordDestination = null;
                    }
                } catch (error) {
                    this.recordDestination = null;
                }
            }

            async reinitializeAudio() {
                try {
                    this.showLoading(true, 'Reinitializing audio...');
                    this.cleanupAudio();
                    await new Promise(resolve => setTimeout(resolve, 200));
                    await this.setupAudio();
                    this.showLoading(false);
                } catch (error) {
                    this.showLoading(false);
                    throw error;
                }
            }

            cleanupAudio() {
                // Cleanup metronome
                if (this.metronome) {
                    try {
                        if (this.metronome.dispose) {
                            this.metronome.dispose();
                        }
                    } catch (e) {
                        // Ignore disposal errors
                    }
                    this.metronome = null;
                }
                
                // Cleanup pan nodes
                if (this.panNodes && this.panNodes.length > 0) {
                    this.panNodes.forEach((node, index) => {
                        if (node) {
                            try {
                                if (node.dispose) {
                                    node.dispose();
                                }
                            } catch (e) {
                                // Ignore disposal errors
                            }
                        }
                    });
                    this.panNodes = [];
                }
                
                // Cleanup effects
                Object.keys(this.effects).forEach(key => {
                    const effect = this.effects[key];
                    if (effect) {
                        try {
                            if (effect.dispose) {
                                effect.dispose();
                            }
                        } catch (e) {
                            // Ignore disposal errors
                        }
                    }
                });
                this.effects = {};
            }

            // === UI Setup ===
            setupUI() {
                try {
                    this.setupFileHandling();
                    this.setupControls();
                    this.setupSliders();
                    this.setupPatternButtons();
                    this.enableButtons();
                } catch (error) {
                    throw error;
                }
            }

            setupFileHandling() {
                const dropZone = this.safelyGetElement('dropZone');
                const fileInput = this.safelyGetElement('fileInput');

                if (dropZone) {
                    // Prevent default drag behaviors
                    ['dragenter', 'dragover', 'dragleave', 'drop'].forEach(eventName => {
                        dropZone.addEventListener(eventName, this.preventDefaults.bind(this), false);
                        document.body.addEventListener(eventName, this.preventDefaults.bind(this), false);
                    });

                    // Highlight drop zone when item is dragged over it
                    ['dragenter', 'dragover'].forEach(eventName => {
                        dropZone.addEventListener(eventName, () => {
                            if (!this.state.isLoading && this.state.audioStarted) {
                                dropZone.classList.add('dragover');
                            }
                        }, false);
                    });

                    ['dragleave', 'drop'].forEach(eventName => {
                        dropZone.addEventListener(eventName, () => {
                            dropZone.classList.remove('dragover');
                        }, false);
                    });

                    // Handle dropped files
                    dropZone.addEventListener('drop', (e) => {
                        if (!this.state.isLoading && this.state.audioStarted) {
                            const files = e.dataTransfer.files;
                            this.handleFiles(files);
                        }
                    }, false);
                    
                    // Update drop zone state based on audio
                    this.updateDropZoneState();
                }

                if (fileInput) {
                    this.addManagedEventListener(fileInput, 'change', (e) => {
                        this.handleFiles(e.target.files);
                        // Reset input value to allow re-selection of same files
                        e.target.value = '';
                    });
                }
            }

            preventDefaults(e) {
                e.preventDefault();
                e.stopPropagation();
            }

            updateDropZoneState() {
                const dropZone = this.safelyGetElement('dropZone');
                if (dropZone) {
                    if (this.state.isLoading || !this.state.audioStarted) {
                        dropZone.classList.add('disabled');
                    } else {
                        dropZone.classList.remove('disabled');
                    }
                }
            }

            addManagedEventListener(element, event, handler, options = false) {
                if (!element) return;
                
                const key = `${element.id || Math.random().toString(36)}-${event}`;
                
                // Remove existing handler if any
                const existingHandler = this.eventListeners.get(key);
                if (existingHandler) {
                    element.removeEventListener(event, existingHandler, options);
                }
                
                // Add new handler
                element.addEventListener(event, handler, options);
                this.eventListeners.set(key, handler);
            }

            setupControls() {
                const controls = [
                    { id: 'playBtn', handler: () => this.toggleSequencer() },
                    { id: 'stopBtn', handler: () => this.stopSequencer() },
                    { id: 'randomBtn', handler: () => this.regenerateSamples() },
                    { id: 'recordBtn', handler: () => this.toggleRecording() },
                    { id: 'metronomeBtn', handler: () => this.toggleMetronome() }
                ];

                controls.forEach(({ id, handler }) => {
                    const element = this.safelyGetElement(id);
                    if (element) {
                        this.addManagedEventListener(element, 'click', handler.bind(this));
                    }
                });

                // BPM input with validation
                const bpmInput = this.safelyGetElement('bpmInput');
                if (bpmInput) {
                    this.addManagedEventListener(bpmInput, 'input', this.debounce((e) => {
                        let value = parseInt(e.target.value) || this.config.minBPM;
                        value = Math.max(this.config.minBPM, Math.min(this.config.maxBPM, value));
                        e.target.value = value;
                        this.setBPM(value);
                    }, 300));
                    
                    // Prevent invalid input
                    this.addManagedEventListener(bpmInput, 'keypress', (e) => {
                        if (!/[0-9]/.test(e.key) && e.key !== 'Backspace' && e.key !== 'Delete') {
                            e.preventDefault();
                        }
                    });
                }

                // Sequencer length input with validation
                const lengthInput = this.safelyGetElement('lengthInput');
                if (lengthInput) {
                    this.addManagedEventListener(lengthInput, 'input', this.debounce((e) => {
                        let value = parseInt(e.target.value) || this.config.minSequencerLength;
                        value = Math.max(this.config.minSequencerLength, Math.min(this.config.maxSequencerLength, value));
                        e.target.value = value;
                        this.changeSequencerLength(value);
                    }, 300));
                    
                    // Prevent invalid input
                    this.addManagedEventListener(lengthInput, 'keypress', (e) => {
                        if (!/[0-9]/.test(e.key) && e.key !== 'Backspace' && e.key !== 'Delete') {
                            e.preventDefault();
                        }
                    });
                }
            }

            debounce(func, wait) {
                let timeout;
                return function executedFunction(...args) {
                    const later = () => {
                        clearTimeout(timeout);
                        func(...args);
                    };
                    clearTimeout(timeout);
                    timeout = setTimeout(later, wait);
                };
            }

            throttle(func, limit) {
                let inThrottle;
                return function(...args) {
                    if (!inThrottle) {
                        func.apply(this, args);
                        inThrottle = true;
                        setTimeout(() => inThrottle = false, limit);
                    }
                };
            }

            setupSliders() {
                const sliders = [
                    { id: 'randomStart', valueId: 'randomStartValue', suffix: '', decimals: 2, handler: null },
                    { id: 'polyphony', valueId: 'polyphonyValue', suffix: '', decimals: 0, handler: null },
                    { id: 'volume', valueId: 'volumeValue', suffix: '', decimals: 2, handler: (value) => this.updateEffect('volume', value) },
                    { id: 'metronomeVolume', valueId: 'metronomeVolumeValue', suffix: '', decimals: 2, handler: (value) => this.updateMetronomeVolume(value) }
                ];

                sliders.forEach(({ id, valueId, suffix, decimals, handler }) => {
                    const element = this.safelyGetElement(id);
                    const valueElement = this.safelyGetElement(valueId);
                    
                    if (element && valueElement) {
                        const updateValue = (e) => {
                            const value = parseFloat(e.target.value);
                            const displayValue = decimals === 0 ? Math.round(value) : value.toFixed(decimals);
                            valueElement.textContent = displayValue + suffix;
                            if (handler) {
                                handler(value);
                            }
                        };
                        
                        this.addManagedEventListener(element, 'input', updateValue);
                        
                        // Initialize display
                        updateValue({ target: element });
                    }
                });

                this.setupSampleLengthSliders();
            }

            setupSampleLengthSliders() {
                const minSlider = this.safelyGetElement('minSampleLength');
                const maxSlider = this.safelyGetElement('maxSampleLength');
                const minDisplay = this.safelyGetElement('minSampleLengthValue');
                const maxDisplay = this.safelyGetElement('maxSampleLengthValue');
                
                const updateSampleLengths = this.debounce(() => {
                    this.regenerateSampleLengths();
                }, 100);
                
                const formatDuration = (ms) => {
                    if (ms >= 1000) {
                        return (ms / 1000).toFixed(1) + 's';
                    }
                    return ms + 'ms';
                };
                
                if (minSlider && minDisplay) {
                    this.addManagedEventListener(minSlider, 'input', (e) => {
                        const value = Math.max(10, Math.min(15000, parseFloat(e.target.value)));
                        e.target.value = value;
                        minDisplay.textContent = formatDuration(value);
                        
                        // Ensure max is at least 100ms more than min
                        if (maxSlider && value >= parseFloat(maxSlider.value) - 100) {
                            const newMax = Math.min(20000, value + 100);
                            maxSlider.value = newMax;
                            if (maxDisplay) {
                                maxDisplay.textContent = formatDuration(newMax);
                            }
                        }
                        
                        updateSampleLengths();
                    });
                    
                    // Initialize display
                    minDisplay.textContent = formatDuration(parseFloat(minSlider.value));
                }
                
                if (maxSlider && maxDisplay) {
                    this.addManagedEventListener(maxSlider, 'input', (e) => {
                        const value = Math.max(100, Math.min(20000, parseFloat(e.target.value)));
                        e.target.value = value;
                        maxDisplay.textContent = formatDuration(value);
                        
                        // Ensure min is at least 100ms less than max
                        if (minSlider && value <= parseFloat(minSlider.value) + 100) {
                            const newMin = Math.max(10, value - 100);
                            minSlider.value = newMin;
                            if (minDisplay) {
                                minDisplay.textContent = formatDuration(newMin);
                            }
                        }
                        
                        updateSampleLengths();
                    });
                    
                    // Initialize display
                    maxDisplay.textContent = formatDuration(parseFloat(maxSlider.value));
                }
            }

            setupPatternButtons() {
                const patternButtons = document.querySelectorAll('.pattern-btn');
                patternButtons.forEach(btn => {
                    this.addManagedEventListener(btn, 'click', this.handlePatternButtonClick);
                });
            }

            handlePatternButtonClick(e) {
                const action = e.target.dataset.action;
                if (action && typeof this[action] === 'function') {
                    try {
                        this[action]();
                    } catch (error) {
                        this.updateStatus(`Pattern operation failed`, 'error', 3000);
                    }
                }
            }

            enableButtons() {
                const buttons = document.querySelectorAll('.pattern-btn, .button:not(:disabled)');
                buttons.forEach(btn => {
                    btn.disabled = false;
                });
            }

            updateEffect(effectType, value) {
                try {
                    if (effectType === 'volume' && this.effects.volume) {
                        const dbValue = value > 0 ? Tone.gainToDb(Math.max(0.01, value)) : -60;
                        this.effects.volume.volume.rampTo(Math.max(-60, Math.min(0, dbValue)), 0.05);
                    }
                } catch (error) {
                    // Ignore effect update errors
                }
            }

            updateMetronomeVolume(value) {
                try {
                    if (this.metronomeGain) {
                        const dbValue = value > 0 ? Tone.gainToDb(Math.max(0.01, value)) : -60;
                        this.metronomeGain.gain.rampTo(Math.max(-60, Math.min(0, dbValue)), 0.05);
                    }
                } catch (error) {
                    // Ignore metronome volume update errors
                }
            }

            updateAllControls() {
                // Update all sliders
                ['randomStart', 'polyphony', 'volume', 'metronomeVolume'].forEach(id => {
                    const element = this.safelyGetElement(id);
                    if (element) {
                        element.dispatchEvent(new Event('input'));
                    }
                });
                
                // Update BPM display
                const bpmInput = this.safelyGetElement('bpmInput');
                if (bpmInput) {
                    bpmInput.value = this.bpm;
                }
                
                // Update length display
                const lengthInput = this.safelyGetElement('lengthInput');
                if (lengthInput) {
                    lengthInput.value = this.sequencerLength;
                }
                
                // Update drop zone state
                this.updateDropZoneState();
            }

            // === Metronome Control ===
            toggleMetronome() {
                if (!this.state.audioStarted) {
                    this.updateStatus('Please activate audio system first', 'error', 3000);
                    return;
                }
                
                this.state.metronomeEnabled = !this.state.metronomeEnabled;
                
                const metronomeBtn = this.safelyGetElement('metronomeBtn');
                if (metronomeBtn) {
                    if (this.state.metronomeEnabled) {
                        metronomeBtn.classList.add('metronome-active');
                        metronomeBtn.textContent = '🔇 METRONOME';
                    } else {
                        metronomeBtn.classList.remove('metronome-active');
                        metronomeBtn.textContent = '🔊 METRONOME';
                    }
                }
                
                // If sequencer is playing, restart it to apply metronome changes
                if (this.state.isPlaying) {
                    this.stopSequencer();
                    setTimeout(() => this.startSequencer(), 100);
                }
            }

            // === File Processing ===
            async handleFiles(files) {
                if (!files || files.length === 0) {
                    this.updateStatus('No files selected', 'error', 3000);
                    return;
                }

                if (!this.state.audioStarted) {
                    this.updateStatus('Please click to activate audio system first', 'error', 3000);
                    return;
                }

                if (this.state.isLoading) {
                    this.updateStatus('Another file operation is in progress', 'error', 3000);
                    return;
                }

                // Validate file count
                if (files.length > this.config.maxFiles) {
                    this.updateStatus(`Too many files. Maximum is ${this.config.maxFiles}`, 'error', 3000);
                    return;
                }

                const audioFiles = this.validateAudioFiles(files);
                
                if (audioFiles.length === 0) {
                    this.updateStatus('No valid audio files found (WAV/AIFF only)', 'error', 3000);
                    return;
                }

                this.updateStatus(`Loading ${audioFiles.length} files...`, 'loading');
                this.showLoading(true, `Processing ${audioFiles.length} files...`);

                try {
                    await this.loadAudioFiles(audioFiles);
                } catch (error) {
                    this.updateStatus('Failed to load audio files: ' + error.message, 'error');
                    await this.recoverFromError(error, 'file');
                } finally {
                    this.showLoading(false);
                }
            }

            validateAudioFiles(files) {
                return Array.from(files).filter(file => {
                    const fileName = file.name.toLowerCase();
                    const validExtensions = ['.wav', '.aiff', '.aif'];
                    const hasValidExtension = validExtensions.some(ext => fileName.endsWith(ext));
                    const hasValidSize = file.size > this.config.minFileSize && file.size < this.config.maxFileSize;
                    
                    if (!hasValidSize && file.size > this.config.maxFileSize) {
                        const sizeInMB = (file.size / (1024 * 1024)).toFixed(2);
                        this.updateStatus(`File too large: ${file.name} (${sizeInMB}MB)`, 'error', 5000);
                    }
                    
                    return hasValidExtension && hasValidSize;
                });
            }

            async loadAudioFiles(audioFiles) {
                this.audioFiles = [];
                let successCount = 0;
                let failCount = 0;
                
                for (let i = 0; i < audioFiles.length; i++) {
                    const file = audioFiles[i];
                    try {
                        this.updateStatus(`Loading ${file.name}... (${i + 1}/${audioFiles.length})`, 'loading');
                        this.showLoading(true, `Loading ${file.name}... (${i + 1}/${audioFiles.length})`);
                        
                        const arrayBuffer = await this.readFileAsArrayBuffer(file);
                        
                        if (!arrayBuffer || arrayBuffer.byteLength === 0) {
                            throw new Error('Empty or invalid file');
                        }
                        
                        const audioBuffer = await this.decodeAudioData(arrayBuffer);
                        
                        if (this.validateAudioBuffer(audioBuffer)) {
                            this.audioFiles.push({
                                name: file.name,
                                buffer: audioBuffer,
                                duration: audioBuffer.duration,
                                size: file.size,
                                sampleRate: audioBuffer.sampleRate,
                                channels: audioBuffer.numberOfChannels
                            });
                            successCount++;
                        } else {
                            failCount++;
                        }
                        
                    } catch (error) {
                        failCount++;
                    }
                    
                    // Yield to prevent UI blocking
                    if (i % 5 === 0) {
                        await new Promise(resolve => setTimeout(resolve, 10));
                    }
                }

                if (this.audioFiles.length > 0) {
                    await this.generateSamples();
                    
                    let statusMessage = `${successCount} files loaded successfully`;
                    if (failCount > 0) {
                        statusMessage += ` (${failCount} files failed)`;
                    }
                    statusMessage += ` - 16 samples ready`;
                    
                    this.updateStatus(statusMessage, 'success', 5000);
                } else {
                    this.updateStatus('Could not load any audio files. Please check file format and size.', 'error');
                }
            }

            async readFileAsArrayBuffer(file) {
                return new Promise((resolve, reject) => {
                    const reader = new FileReader();
                    
                    reader.onload = (e) => resolve(e.target.result);
                    reader.onerror = (e) => reject(new Error(`File reading failed: ${e.target.error?.message || 'Unknown error'}`));
                    reader.onabort = (e) => reject(new Error('File reading aborted'));
                    
                    reader.readAsArrayBuffer(file);
                });
            }

            async decodeAudioData(arrayBuffer) {
                const attempts = [
                    // Try with Tone.js context first
                    async () => {
                        const context = Tone.getContext();
                        return await context.decodeAudioData(arrayBuffer.slice());
                    },
                    // Try with new AudioContext
                    async () => {
                        const audioContext = new (window.AudioContext || window.webkitAudioContext)();
                        try {
                            const result = await audioContext.decodeAudioData(arrayBuffer.slice());
                            audioContext.close();
                            return result;
                        } catch (error) {
                            audioContext.close();
                            throw error;
                        }
                    },
                    // Try with callback-based API for older browsers
                    async () => {
                        const audioContext = new (window.AudioContext || window.webkitAudioContext)();
                        return new Promise((resolve, reject) => {
                            audioContext.decodeAudioData(
                                arrayBuffer.slice(),
                                (buffer) => {
                                    audioContext.close();
                                    resolve(buffer);
                                },
                                (error) => {
                                    audioContext.close();
                                    reject(error);
                                }
                            );
                        });
                    }
                ];

                let lastError;
                for (let i = 0; i < attempts.length; i++) {
                    try {
                        const result = await attempts[i]();
                        if (result) return result;
                    } catch (error) {
                        lastError = error;
                    }
                }
                
                throw new Error(`All audio decode attempts failed: ${lastError?.message || 'Unknown error'}`);
            }

            validateAudioBuffer(audioBuffer) {
                return audioBuffer && 
                       typeof audioBuffer.duration === 'number' &&
                       audioBuffer.duration > 0.01 && 
                       audioBuffer.duration < 1800 && // 30 minutes max
                       audioBuffer.numberOfChannels > 0 &&
                       audioBuffer.numberOfChannels <= 8 &&
                       audioBuffer.sampleRate >= 8000 &&
                       audioBuffer.sampleRate <= 192000 &&
                       audioBuffer.length > 0 &&
                       audioBuffer.length < audioBuffer.sampleRate * 1800; // 30 minutes max
            }

            async generateSamples(preserveSettings = false) {
                try {
                    this.samples = [];
                    
                    const minElement = this.safelyGetElement('minSampleLength');
                    const maxElement = this.safelyGetElement('maxSampleLength');
                    const minLength = minElement ? Math.max(10, parseFloat(minElement.value)) : 50;
                    const maxLength = maxElement ? Math.max(minLength + 10, parseFloat(maxElement.value)) : 500;
                    
                    for (let i = 0; i < 16; i++) {
                        if (this.audioFiles.length > 0) {
                            const randomFileIndex = Math.floor(Math.random() * this.audioFiles.length);
                            const audioFile = this.audioFiles[randomFileIndex];
                            
                            const sampleLength = minLength + Math.random() * (maxLength - minLength);
                            const sampleDuration = sampleLength / 1000;
                            const maxStartTime = Math.max(0, audioFile.duration - sampleDuration - 0.1);
                            const randomStart = Math.random() * Math.max(0, maxStartTime);
                            
                            const sample = {
                                fileIndex: randomFileIndex,
                                startTime: randomStart,
                                length: sampleLength,
                                name: this.generateSampleName(audioFile.name, i),
                                trackNumber: i + 1
                            };

                            this.samples.push(sample);
                        }
                    }
                    
                    // Only reset control values on initial load
                    if (!preserveSettings) {
                        this.resetControlValues();
                    }
                    
                    this.scheduleUIUpdate(() => {
                        this.createSequencerTable();
                        this.updatePatternDisplay();
                    });
                    
                } catch (error) {
                    throw error;
                }
            }

            scheduleUIUpdate(updateFunction) {
                if (this.pendingUIUpdates.has(updateFunction) || this.state.isDestroying) return;
                
                this.pendingUIUpdates.add(updateFunction);
                requestAnimationFrame(() => {
                    if (this.state.isDestroying) return;
                    try {
                        updateFunction();
                    } catch (error) {
                        // Ignore UI update errors
                    } finally {
                        this.pendingUIUpdates.delete(updateFunction);
                    }
                });
            }

            generateSampleName(fileName, index) {
                const baseName = fileName.replace(/\.[^/.]+$/, '').replace(/[^a-zA-Z0-9]/g, '');
                const shortName = baseName.length > 6 ? baseName.substring(0, 6) + '..' : baseName;
                return `${shortName}${String(index + 1).padStart(2, '0')}`;
            }

            resetControlValues() {
                this.panValues = Array(16).fill(0);
                this.chromaticPitch = Array(16).fill(0);
                this.masterPitch = 0;
                
                // Reset pan nodes
                this.panNodes.forEach((node, index) => {
                    if (node && node.setPan) {
                        try {
                            node.setPan(0);
                        } catch (e) {
                            // Ignore pan reset errors
                        }
                    }
                });
            }

            regenerateSampleLengths() {
                if (this.samples.length === 0) return;
                
                try {
                    const minElement = this.safelyGetElement('minSampleLength');
                    const maxElement = this.safelyGetElement('maxSampleLength');
                    const minLength = minElement ? Math.max(10, parseFloat(minElement.value)) : 50;
                    const maxLength = maxElement ? Math.max(minLength + 10, parseFloat(maxElement.value)) : 500;
                    
                    let changed = false;
                    this.samples.forEach(sample => {
                        const oldLength = sample.length;
                        sample.length = minLength + Math.random() * (maxLength - minLength);
                        if (Math.abs(oldLength - sample.length) > 1) {
                            changed = true;
                        }
                    });
                    
                    if (changed) {
                        this.updateStatus('Sample lengths updated', 'success', 2000);
                    }
                } catch (error) {
                    // Ignore sample length regeneration errors
                }
            }

            async regenerateSamples() {
                if (this.audioFiles.length === 0) {
                    this.updateStatus('Please load files first', 'error', 3000);
                    return;
                }
                
                if (this.state.isLoading) {
                    this.updateStatus('Another operation is in progress', 'error', 3000);
                    return;
                }
                
                try {
                    this.showLoading(true, 'Generating new samples...');
                    await this.generateSamples(true); // Preserve settings
                    this.updateStatus('16 new samples generated', 'success', 3000);
                } catch (error) {
                    this.updateStatus('Sample generation failed: ' + error.message, 'error');
                } finally {
                    this.showLoading(false);
                }
            }

            // === Sequencer Table Creation ===
            createSequencerTable() {
                if (this.state.isUpdatingUI || this.state.isDestroying) {
                    return;
                }
                
                const table = this.safelyGetElement('sequencerTable');
                if (!table) {
                    return;
                }
                
                try {
                    // Set UI update flag
                    this.state.isUpdatingUI = true;
                    
                    // Update CSS custom property
                    document.documentElement.style.setProperty('--step-count', this.sequencerLength);
                    
                    // Create table content
                    const fragment = document.createDocumentFragment();
                    
                    fragment.appendChild(this.createHeaderRow());
                    fragment.appendChild(this.createOctaveRow());
                    
                    for (let track = 0; track < 16; track++) {
                        fragment.appendChild(this.createTrackRow(track));
                    }
                    
                    // Update table efficiently
                    while (table.firstChild) {
                        table.removeChild(table.firstChild);
                    }
                    table.appendChild(fragment);
                    
                    // Clear UI update flag
                    this.state.isUpdatingUI = false;
                    
                } catch (error) {
                    this.state.isUpdatingUI = false;
                    this.recoverFromError(error, 'ui');
                }
            }

            createHeaderRow() {
                const headerRow = document.createElement('tr');
                
                const headers = [
                    { class: 'col-dl', text: 'DL', bg: '#27ae60', color: 'white' },
                    { class: 'col-track', text: '', bg: null },
                    { class: 'col-pitch', text: 'PITCH', bg: '#f39c12', color: 'white' },
                    { class: 'col-pan', text: 'PAN', bg: '#3498db', color: 'white' }
                ];
                
                headers.forEach(header => {
                    const th = document.createElement('th');
                    th.className = header.class;
                    const div = this.createHeaderLabel(header.text, header.bg, header.color);
                    th.appendChild(div);
                    headerRow.appendChild(th);
                });
                
                for (let step = 0; step < this.sequencerLength; step++) {
                    const th = document.createElement('th');
                    th.className = 'col-step';
                    const div = this.createHeaderLabel(String(step + 1));
                    th.appendChild(div);
                    headerRow.appendChild(th);
                }
                
                return headerRow;
            }

            createHeaderLabel(text, bg = null, color = null) {
                const div = document.createElement('div');
                div.className = 'header-label';
                div.textContent = text;
                if (bg) {
                    div.style.background = bg;
                    div.style.color = color || 'white';
                }
                return div;
            }

            createOctaveRow() {
                const row = document.createElement('tr');
                
                // Download all button
                const zipTd = document.createElement('td');
                zipTd.className = 'col-dl';
                const zipBtn = this.createButton('download-all-btn', '📦', 'Download All Samples as ZIP');
                zipBtn.addEventListener('click', () => this.downloadAllSamplesAsZip());
                zipTd.appendChild(zipBtn);
                row.appendChild(zipTd);
                
                // Octave label
                const octaveTd = document.createElement('td');
                octaveTd.className = 'col-track';
                const octaveLabel = this.createTrackLabel('OCTAVE', '#ff6b47', 'white');
                octaveTd.appendChild(octaveLabel);
                row.appendChild(octaveTd);
                
                // Master pitch control
                const masterPitchTd = document.createElement('td');
                masterPitchTd.className = 'col-pitch';
                
                const container = document.createElement('div');
                container.className = 'pitch-control-container';
                container.style.background = '#f39c12';
                
                const label = document.createElement('div');
                label.style.fontSize = '7px';
                label.style.fontWeight = 'bold';
                label.style.color = 'white';
                label.textContent = 'MASTER';
                
                const slider = document.createElement('input');
                slider.type = 'range';
                slider.className = 'chromatic-slider';
                slider.id = 'masterPitchSlider';
                slider.min = '0';
                slider.max = '24';
                slider.value = String(Math.round((this.masterPitch || 0) * 12 + 12));
                slider.style.width = '40px';
                slider.style.height = '10px';
                slider.title = 'Master Pitch Control';
                
                const display = document.createElement('div');
                display.className = 'pitch-value-display';
                display.id = 'master-pitch-value';
                display.style.color = 'white';
                display.style.fontSize = '6px';
                const currentSemitones = Math.round((this.masterPitch || 0) * 12);
                display.textContent = currentSemitones > 0 ? `+${currentSemitones}` : String(currentSemitones);
                
                // Event listener
                slider.addEventListener('input', (e) => {
                    const value = parseInt(e.target.value);
                    this.updateMasterPitch(value);
                });
                
                container.appendChild(label);
                container.appendChild(slider);
                container.appendChild(display);
                masterPitchTd.appendChild(container);
                row.appendChild(masterPitchTd);
                
                // Empty pan column
                const panTd = document.createElement('td');
                panTd.className = 'col-pan';
                row.appendChild(panTd);
                
                // Octave buttons
                for (let step = 0; step < this.sequencerLength; step++) {
                    const td = document.createElement('td');
                    td.className = 'col-step';
                    const btn = this.createOctaveButton(step);
                    td.appendChild(btn);
                    row.appendChild(td);
                }
                
                return row;
            }

            updateMasterPitch(sliderValue) {
                this.masterPitch = (sliderValue - 12) / 12;
                
                const display = this.safelyGetElement('master-pitch-value');
                if (display) {
                    const semitones = Math.round(this.masterPitch * 12);
                    display.textContent = semitones > 0 ? `+${semitones}` : String(semitones);
                }
                
                // Update all track pitch displays
                for (let track = 0; track < 16; track++) {
                    const trackSlider = document.querySelector(`input[data-track="${track}"].chromatic-slider`);
                    if (trackSlider) {
                        this.updatePitchValueDisplay(track, trackSlider.value);
                    }
                }
            }

            createTrackRow(track) {
                const row = document.createElement('tr');
                
                // Download button
                const dlTd = document.createElement('td');
                dlTd.className = 'col-dl';
                const dlBtn = this.createButton('download-btn', '💾', `Download Track ${track + 1} Sample`);
                dlBtn.addEventListener('click', () => this.downloadTrackSample(track));
                dlTd.appendChild(dlBtn);
                row.appendChild(dlTd);
                
                // Track label
                const trackTd = document.createElement('td');
                trackTd.className = 'col-track';
                const trackName = this.samples[track] ? this.samples[track].name : `Track${track + 1}`;
                const trackLabel = this.createTrackLabel(trackName, null, null, true);
                trackLabel.addEventListener('click', () => this.playTrackSample(track));
                trackLabel.title = `Click to preview ${trackName}`;
                trackTd.appendChild(trackLabel);
                row.appendChild(trackTd);
                
                // Pitch control
                row.appendChild(this.createPitchControl(track));
                
                // Pan control
                row.appendChild(this.createPanControl(track));
                
                // Step buttons
                for (let step = 0; step < this.sequencerLength; step++) {
                    const stepTd = document.createElement('td');
                    stepTd.className = 'col-step';
                    const stepBtn = this.createStepButton(track, step);
                    stepTd.appendChild(stepBtn);
                    row.appendChild(stepTd);
                }
                
                return row;
            }

            createButton(className, text, title) {
                const btn = document.createElement('button');
                btn.className = className;
                btn.textContent = text;
                btn.title = title;
                btn.type = 'button';
                return btn;
            }

            createTrackLabel(text, bg = null, color = null, clickable = false) {
                const label = document.createElement('div');
                label.className = 'track-label' + (clickable ? ' clickable' : '');
                label.textContent = text;
                if (bg) {
                    label.style.background = bg;
                    label.style.color = color || 'white';
                }
                return label;
            }

            createOctaveButton(step) {
                const btn = document.createElement('button');
                btn.className = 'octave-button';
                btn.dataset.step = step;
                btn.type = 'button';
                btn.title = `Octave control for step ${step + 1}`;
                
                // Set initial display
                this.updateOctaveButtonDisplay(step);
                
                btn.addEventListener('click', () => this.toggleOctave(step));
                return btn;
            }

            createStepButton(track, step) {
                const btn = document.createElement('button');
                btn.className = 'step-button';
                btn.dataset.track = track;
                btn.dataset.step = step;
                btn.type = 'button';
                btn.title = `Track ${track + 1}, Step ${step + 1}`;
                
                // Set initial state
                if (this.pattern[track] && this.pattern[track][step]) {
                    btn.classList.add('active');
                }
                
                // Click handler
                btn.addEventListener('click', () => this.toggleStep(track, step));
                
                // Drag pitch control
                let isDragging = false;
                let startY = 0;
                let startPitch = 0;
                
                btn.addEventListener('mousedown', (e) => {
                    if (this.pattern[track] && this.pattern[track][step]) {
                        isDragging = true;
                        startY = e.clientY;
                        startPitch = this.pitchPattern[track][step] || 0;
                        e.preventDefault();
                    }
                });
                
                const handleMouseMove = (e) => {
                    if (isDragging) {
                        const deltaY = startY - e.clientY;
                        const newPitch = Math.max(-1, Math.min(1, startPitch + (deltaY / 50)));
                        this.pitchPattern[track][step] = newPitch;
                        this.updateStepPitchDisplay(track, step);
                    }
                };
                
                const handleMouseUp = () => {
                    isDragging = false;
                };
                
                document.addEventListener('mousemove', handleMouseMove);
                document.addEventListener('mouseup', handleMouseUp);
                
                // Clean up event listeners when element is removed
                const observer = new MutationObserver((mutations) => {
                    mutations.forEach((mutation) => {
                        mutation.removedNodes.forEach((node) => {
                            if (node === btn || node.contains(btn)) {
                                document.removeEventListener('mousemove', handleMouseMove);
                                document.removeEventListener('mouseup', handleMouseUp);
                                observer.disconnect();
                            }
                        });
                    });
                });
                
                observer.observe(btn.parentNode || document.body, { childList: true });
                
                // Set initial pitch display
                this.updateStepPitchDisplay(track, step);
                
                return btn;
            }

            createPitchControl(track) {
                const td = document.createElement('td');
                td.className = 'col-pitch';
                
                const container = document.createElement('div');
                container.className = 'pitch-control-container';
                
                const slider = document.createElement('input');
                slider.type = 'range';
                slider.className = 'chromatic-slider';
                slider.min = '0';
                slider.max = '24';
                
                const currentPitchValue = this.chromaticPitch[track] || 0;
                slider.value = String(Math.round((currentPitchValue * 12) + 12));
                
                slider.dataset.track = track;
                slider.title = `Pitch control for track ${track + 1}`;
                
                const display = document.createElement('div');
                display.className = 'pitch-value-display';
                display.id = `pitch-value-${track}`;
                
                this.updatePitchValueDisplay(track, slider.value);
                
                slider.addEventListener('input', (e) => {
                    const value = parseInt(e.target.value);
                    this.updateChromaticPitch(track, value);
                    this.updatePitchValueDisplay(track, value);
                });
                
                container.appendChild(slider);
                container.appendChild(display);
                td.appendChild(container);
                
                return td;
            }

            createPanControl(track) {
                const td = document.createElement('td');
                td.className = 'col-pan';
                
                const container = document.createElement('div');
                container.className = 'pitch-control-container';
                
                const slider = document.createElement('input');
                slider.type = 'range';
                slider.className = 'pan-slider';
                slider.min = '-100';
                slider.max = '100';
                
                const currentPanValue = this.panValues[track] || 0;
                slider.value = String(Math.round(currentPanValue * 100));
                
                slider.dataset.track = track;
                slider.title = `Pan control for track ${track + 1}`;
                
                const display = document.createElement('div');
                display.className = 'pitch-value-display';
                display.id = `pan-value-${track}`;
                
                this.updatePanValueDisplay(track, slider.value);
                
                slider.addEventListener('input', (e) => {
                    const value = parseInt(e.target.value);
                    this.updatePan(track, value);
                });
                
                container.appendChild(slider);
                container.appendChild(display);
                td.appendChild(container);
                
                return td;
            }

            // === Pattern Editing ===
            toggleStep(track, step) {
                if (!this.isValidTrackStep(track, step)) return;
                
                if (!this.pattern[track]) {
                    this.pattern[track] = Array(this.sequencerLength).fill(false);
                }
                if (!this.pitchPattern[track]) {
                    this.pitchPattern[track] = Array(this.sequencerLength).fill(0);
                }
                
                this.pattern[track][step] = !this.pattern[track][step];
                
                const button = document.querySelector(`[data-track="${track}"][data-step="${step}"]`);
                if (button) {
                    button.classList.toggle('active', this.pattern[track][step]);
                    if (!this.pattern[track][step]) {
                        this.pitchPattern[track][step] = 0;
                        this.updateStepPitchDisplay(track, step);
                    }
                }
            }

            isValidTrackStep(track, step) {
                return track >= 0 && track < 16 && step >= 0 && step < this.sequencerLength;
            }

            updateStepPitchDisplay(track, step) {
                const button = document.querySelector(`[data-track="${track}"][data-step="${step}"]`);
                if (!button || !this.pitchPattern[track]) return;

                const pitch = this.pitchPattern[track][step] || 0;
                
                button.classList.remove('pitch-high', 'pitch-low');
                
                if (this.pattern[track] && this.pattern[track][step]) {
                    if (pitch > 0.3) {
                        button.classList.add('pitch-high');
                    } else if (pitch < -0.3) {
                        button.classList.add('pitch-low');
                    }
                }
            }

            toggleOctave(step) {
                if (step < 0 || step >= this.sequencerLength) return;
                
                // Ensure array is properly sized
                while (this.octaveSteps.length <= step) {
                    this.octaveSteps.push(0);
                }
                
                const currentState = this.octaveSteps[step] || 0;
                if (currentState === 0) {
                    this.octaveSteps[step] = 1;
                } else if (currentState === 1) {
                    this.octaveSteps[step] = -1;
                } else {
                    this.octaveSteps[step] = 0;
                }
                
                this.updateOctaveButtonDisplay(step);
            }

            updateOctaveButtonDisplay(step) {
                const button = document.querySelector(`[data-step="${step}"].octave-button`);
                if (!button) return;
                
                button.classList.remove('active', 'down');
                
                const octaveValue = this.octaveSteps[step] || 0;
                if (octaveValue === 1) {
                    button.classList.add('active');
                    button.textContent = '▲';
                } else if (octaveValue === -1) {
                    button.classList.add('down');
                    button.textContent = '▼';
                } else {
                    button.textContent = '';
                }
            }

            // === Control Updates ===
            updateChromaticPitch(track, sliderValue) {
                if (track < 0 || track >= 16) return;
                
                this.chromaticPitch[track] = (sliderValue - 12) / 12;
            }

            updatePitchValueDisplay(track, sliderValue) {
                const display = this.safelyGetElement(`pitch-value-${track}`);
                if (display) {
                    const trackSemitones = sliderValue - 12;
                    const masterSemitones = Math.round((this.masterPitch || 0) * 12);
                    
                    if (masterSemitones !== 0) {
                        const totalSemitones = trackSemitones + masterSemitones;
                        const trackStr = trackSemitones > 0 ? `+${trackSemitones}` : `${trackSemitones}`;
                        const totalStr = totalSemitones > 0 ? `+${totalSemitones}` : `${totalSemitones}`;
                        display.textContent = `${trackStr}→${totalStr}`;
                        display.style.fontSize = '6px';
                    } else {
                        display.textContent = trackSemitones > 0 ? `+${trackSemitones}` : `${trackSemitones}`;
                        display.style.fontSize = '7px';
                    }
                }
            }

            updatePan(track, sliderValue) {
                if (track < 0 || track >= 16) return;
                
                const panValue = Math.max(-1, Math.min(1, sliderValue / 100));
                this.panValues[track] = panValue;
                
                // Check if audio system is initialized
                if (!this.state.audioStarted) {
                    this.updatePanValueDisplay(track, sliderValue);
                    return;
                }
                
                // Update pan node
                if (this.panNodes && this.panNodes[track]) {
                    if (this.panNodes[track].setPan) {
                        try {
                            this.panNodes[track].setPan(panValue);
                        } catch (error) {
                            // Ignore pan setting errors
                        }
                    }
                } else {
                    // Try to create pan nodes if they don't exist but audio is started
                    if (this.state.audioStarted && (!this.panNodes || this.panNodes.length === 0)) {
                        this.createPanNodes();
                        // Try again after creation
                        if (this.panNodes && this.panNodes[track] && this.panNodes[track].setPan) {
                            this.panNodes[track].setPan(panValue);
                        }
                    }
                }
                
                this.updatePanValueDisplay(track, sliderValue);
            }

            updatePanValueDisplay(track, sliderValue) {
                const display = this.safelyGetElement(`pan-value-${track}`);
                if (display) {
                    const value = parseInt(sliderValue);
                    if (value === 0) {
                        display.textContent = 'C';
                    } else if (value < 0) {
                        display.textContent = `L${Math.abs(value)}`;
                    } else {
                        display.textContent = `R${value}`;
                    }
                }
            }

            // === Sequencer Length Management ===
            changeSequencerLength(newLength) {
                if (newLength < this.config.minSequencerLength || 
                    newLength > this.config.maxSequencerLength || 
                    newLength === this.sequencerLength) {
                    return;
                }
                
                const wasPlaying = this.state.isPlaying;
                if (wasPlaying) {
                    this.stopSequencer();
                }

                try {
                    // Store current patterns
                    const oldPattern = this.pattern.map(row => [...(row || [])]);
                    const oldPitchPattern = this.pitchPattern.map(row => [...(row || [])]);
                    const oldOctaveSteps = [...this.octaveSteps];
                    
                    // Update length
                    this.sequencerLength = newLength;
                    
                    // Create new patterns
                    this.pattern = this.createPatternArray(newLength);
                    this.pitchPattern = this.createPatternArray(newLength);
                    this.octaveSteps = Array(newLength).fill(0);
                    
                    // Copy existing data
                    const copyLength = Math.min(oldPattern[0]?.length || 0, newLength);
                    for (let track = 0; track < 16; track++) {
                        for (let step = 0; step < copyLength; step++) {
                            if (oldPattern[track] && oldPattern[track][step] !== undefined) {
                                this.pattern[track][step] = oldPattern[track][step];
                            }
                            if (oldPitchPattern[track] && oldPitchPattern[track][step] !== undefined) {
                                this.pitchPattern[track][step] = oldPitchPattern[track][step];
                            }
                        }
                    }
                    
                    // Copy octave steps
                    const octaveCopyLength = Math.min(oldOctaveSteps.length, newLength);
                    for (let step = 0; step < octaveCopyLength; step++) {
                        this.octaveSteps[step] = oldOctaveSteps[step] || 0;
                    }
                    
                    // Update UI
                    this.scheduleUIUpdate(() => {
                        this.createSequencerTable();
                        this.updatePatternDisplay();
                    });
                    
                    // Resume playback if was playing
                    if (wasPlaying) {
                        setTimeout(() => this.startSequencer(), 100);
                    }
                    
                    this.updateStatus(`Pattern length: ${newLength} steps`, 'success', 2000);
                } catch (error) {
                    this.updateStatus('Failed to change sequencer length', 'error', 3000);
                }
            }

            // === BPM Management ===
            setBPM(bpm) {
                if (typeof bpm !== 'number' || isNaN(bpm) || 
                    bpm < this.config.minBPM || bpm > this.config.maxBPM) {
                    return;
                }
                
                this.bpm = bpm;
                
                try {
                    const transport = Tone.getTransport();
                    if (transport && transport.bpm) {
                        transport.bpm.rampTo(this.bpm, 0.1);
                    }
                } catch (error) {
                    // Ignore BPM setting errors
                }
            }

            // === Playback Control ===
            async toggleSequencer() {
                if (!this.state.audioStarted) {
                    this.updateStatus('Please click to activate audio system first', 'error', 3000);
                    return;
                }

                if (this.samples.length === 0) {
                    this.updateStatus('Please load audio files first', 'error', 3000);
                    return;
                }

                try {
                    const playBtn = this.safelyGetElement('playBtn');
                    
                    if (!this.state.isPlaying) {
                        await this.startSequencer();
                        if (playBtn) {
                            playBtn.textContent = '⏸ PAUSE';
                            playBtn.classList.add('active');
                        }
                    } else {
                        this.pauseSequencer();
                        if (playBtn) {
                            playBtn.textContent = '▶ PLAY';
                            playBtn.classList.remove('active');
                        }
                    }
                } catch (error) {
                    const recovered = await this.recoverFromError(error, 'playback');
                    if (!recovered) {
                        this.updateStatus('Failed to toggle playback: ' + error.message, 'error');
                    }
                }
            }

            async startSequencer() {
                if (this.samples.length === 0) {
                    this.updateStatus('Please load audio files first', 'error', 3000);
                    return;
                }

                try {
                    // Stop any existing sequences
                    await this.stopSequencer();
                    
                    // Reset transport
                    const transport = Tone.getTransport();
                    transport.stop();
                    transport.cancel();
                    transport.position = 0;
                    
                    this.state.isPlaying = true;
                    this.currentStep = 0;
                    
                    transport.bpm.value = this.bpm;
                    
                    // Create main sequencer
                    const steps = Array.from({length: this.sequencerLength}, (_, i) => i);
                    this.sequence = new Tone.Sequence((time, step) => {
                        if (this.state.isPlaying && !this.state.isDestroying) {
                            this.scheduleStepEvents(time, step);
                        }
                    }, steps, "16n");

                    // Create metronome sequence if enabled
                    if (this.state.metronomeEnabled && this.metronome) {
                        this.metronomeSequence = new Tone.Sequence((time, beat) => {
                            if (this.state.isPlaying && this.state.metronomeEnabled && !this.state.isDestroying) {
                                const frequency = beat === 0 ? "C5" : "C4";
                                const velocity = beat === 0 ? 0.8 : 0.5;
                                this.metronome.triggerAttackRelease(frequency, "32n", time, velocity);
                            }
                        }, [0, 1, 2, 3], "4n");
                        
                        this.metronomeSequence.start(0);
                    }

                    this.sequence.start(0);
                    transport.start("+0.1");
                    
                    this.updateStatus('Playing...', 'success', 2000);
                } catch (error) {
                    this.state.isPlaying = false;
                    this.cleanupSequence();
                    throw new Error(`Failed to start sequencer: ${error.message}`);
                }
            }

            pauseSequencer() {
                this.state.isPlaying = false;
                
                try {
                    const transport = Tone.getTransport();
                    if (transport) {
                        transport.pause();
                    }
                    
                    this.clearStepDisplay();
                    this.updateStatus('Paused', 'normal', 2000);
                } catch (error) {
                    // Ignore pause errors
                }
            }

            async stopSequencer() {
                this.state.isPlaying = false;
                
                try {
                    const transport = Tone.getTransport();
                    if (transport) {
                        transport.stop();
                        transport.cancel();
                        transport.position = 0;
                    }
                    
                    this.cleanupSequence();
                    this.cleanupMetronomeSequence();
                    this.cleanupPlayers();
                    this.clearStepDisplay();
                    
                    const playBtn = this.safelyGetElement('playBtn');
                    if (playBtn) {
                        playBtn.textContent = '▶ PLAY';
                        playBtn.classList.remove('active');
                    }
                    
                    this.updateStatus('Stopped', 'normal', 2000);
                } catch (error) {
                    // Ignore stop errors
                }
            }

            cleanupSequence() {
                if (this.sequence) {
                    try {
                        this.sequence.stop();
                        this.sequence.dispose();
                    } catch (error) {
                        // Ignore cleanup errors
                    }
                    this.sequence = null;
                }
            }

            cleanupMetronomeSequence() {
                if (this.metronomeSequence) {
                    try {
                        this.metronomeSequence.stop();
                        this.metronomeSequence.dispose();
                    } catch (error) {
                        // Ignore cleanup errors
                    }
                    this.metronomeSequence = null;
                }
            }

            cleanupPlayers() {
                if (this.cleanupInProgress) return;
                this.cleanupInProgress = true;
                
                const now = performance.now();
                
                // Process cleanup queue in batches
                const batchSize = Math.min(20, this.playerCleanupQueue.length);
                if (batchSize > 0) {
                    const tasks = this.playerCleanupQueue.splice(0, batchSize);
                    
                    // Use setTimeout for immediate cleanup during stop
                    setTimeout(() => {
                        tasks.forEach(task => {
                            try {
                                task();
                            } catch (error) {
                                // Ignore cleanup errors
                            }
                        });
                    }, 0);
                }
                
                // Clean up active players
                const playersToClean = [];
                for (const [playerId, playerInfo] of this.activePlayers) {
                    playersToClean.push({ playerId, playerInfo });
                }
                
                // Clear the map immediately
                this.activePlayers.clear();
                
                // Dispose players asynchronously
                setTimeout(() => {
                    playersToClean.forEach(({ playerInfo }) => {
                        try {
                            if (playerInfo.player && playerInfo.player.state !== 'disposed') {
                                if (playerInfo.player.state !== 'stopped') {
                                    playerInfo.player.stop();
                                }
                                playerInfo.player.dispose();
                            }
                            if (playerInfo.fadeGain && playerInfo.fadeGain.dispose) {
                                playerInfo.fadeGain.dispose();
                            }
                        } catch (error) {
                            // Ignore cleanup errors
                        }
                    });
                }, 10);
                
                this.lastCleanup = now;
                
                setTimeout(() => {
                    this.cleanupInProgress = false;
                }, 50);
            }

            // === Step Event Scheduling ===
            scheduleStepEvents(time, step) {
                if (!this.state.isPlaying || this.state.isDestroying) return;
                
                this.currentStep = step;

                // Schedule UI update
                Tone.Draw.schedule(() => {
                    if (this.state.isPlaying && !this.state.isDestroying) {
                        this.updateStepDisplay(step);
                    }
                }, time);

                // Collect active tracks for this step
                const activeTracksInStep = [];
                for (let track = 0; track < 16; track++) {
                    if (this.pattern[track] && this.pattern[track][step] && this.samples[track]) {
                        activeTracksInStep.push(track);
                    }
                }

                if (activeTracksInStep.length === 0) return;

                // Get polyphony setting
                const polyphonyElement = this.safelyGetElement('polyphony');
                const maxPolyphony = polyphonyElement ? Math.max(1, Math.min(8, parseInt(polyphonyElement.value))) : 1;
                
                // Enforce polyphony limit
                this.enforcePolyphony(maxPolyphony, activeTracksInStep.length, time);

                // Schedule audio for active tracks
                activeTracksInStep.forEach(track => {
                    try {
                        this.scheduleTrackAudio(track, time);
                    } catch (error) {
                        // Ignore track scheduling errors
                    }
                });
            }

            enforcePolyphony(maxPolyphony, newTracksCount, time) {
                const currentTime = Tone.now();
                
                // Remove expired players
                const expiredPlayers = [];
                for (const [playerId, playerInfo] of this.activePlayers) {
                    if (currentTime > playerInfo.endTime + 0.5) {
                        expiredPlayers.push(playerId);
                    }
                }
                
                expiredPlayers.forEach(playerId => {
                    const playerInfo = this.activePlayers.get(playerId);
                    if (playerInfo) {
                        this.playerCleanupQueue.push(() => {
                            try {
                                if (playerInfo.fadeGain) {
                                    playerInfo.fadeGain.dispose();
                                }
                                if (playerInfo.player) {
                                    playerInfo.player.dispose();
                                }
                            } catch (e) {
                                // Ignore disposal errors
                            }
                        });
                    }
                    this.activePlayers.delete(playerId);
                });

                // Calculate players to stop
                const currentPlayerCount = this.activePlayers.size;
                const playersToStop = Math.max(0, currentPlayerCount + newTracksCount - maxPolyphony);
                
                if (playersToStop > 0) {
                    const sortedPlayers = Array.from(this.activePlayers.entries())
                        .sort((a, b) => a[1].startTime - b[1].startTime)
                        .slice(0, playersToStop);
                    
                    sortedPlayers.forEach(([playerId, playerInfo]) => {
                        try {
                            if (playerInfo.player) {
                                // Fade out quickly before stopping
                                if (playerInfo.fadeGain) {
                                    playerInfo.fadeGain.gain.linearRampToValueAtTime(0, time + 0.01);
                                }
                                playerInfo.player.stop(time + 0.01);
                                
                                // Schedule cleanup
                                Tone.getTransport().schedule(() => {
                                    this.playerCleanupQueue.push(() => {
                                        try {
                                            if (playerInfo.fadeGain) {
                                                playerInfo.fadeGain.dispose();
                                            }
                                            if (playerInfo.player) {
                                                playerInfo.player.dispose();
                                            }
                                        } catch (e) {
                                            // Ignore disposal errors
                                        }
                                    });
                                }, time + 0.02);
                            }
                        } catch (error) {
                            // Ignore stop errors
                        }
                        this.activePlayers.delete(playerId);
                    });
                }
                
                // Process cleanup queue periodically
                if (performance.now() - this.lastCleanup > this.config.cleanupInterval) {
                    this.processCleanupQueue();
                }
            }

            processCleanupQueue() {
                if (this.playerCleanupQueue.length === 0) return;
                
                const batchSize = Math.min(10, this.playerCleanupQueue.length);
                const tasks = this.playerCleanupQueue.splice(0, batchSize);
                
                // Use requestIdleCallback for non-critical cleanup
                const cleanup = () => {
                    tasks.forEach(task => {
                        try {
                            task();
                        } catch (error) {
                            // Ignore cleanup task errors
                        }
                    });
                };
                
                if ('requestIdleCallback' in window) {
                    requestIdleCallback(cleanup, { timeout: 50 });
                } else {
                    setTimeout(cleanup, 10);
                }
                
                this.lastCleanup = performance.now();
            }

            scheduleTrackAudio(track, scheduledTime) {
                const sample = this.samples[track];
                if (!sample || !this.audioFiles[sample.fileIndex]) return;

                try {
                    const audioFile = this.audioFiles[sample.fileIndex];
                    if (!audioFile || !audioFile.buffer) {
                        return;
                    }
                    
                    // Calculate start position with randomization
                    const randomStartElement = this.safelyGetElement('randomStart');
                    const randomStartAmount = randomStartElement ? Math.max(0, Math.min(1, parseFloat(randomStartElement.value))) : 0;
                    const baseStart = Math.max(0, sample.startTime);
                    const maxRandomOffset = Math.min(audioFile.duration * 0.5, randomStartAmount);
                    const randomOffset = (Math.random() - 0.5) * maxRandomOffset;
                    let fileStartTime = Math.max(0, Math.min(audioFile.duration - 0.1, baseStart + randomOffset));
                    
                    let sampleLength = Math.max(0.01, sample.length / 1000);
                    let playbackRate = 1;

                    // Apply octave settings
                    const octaveValue = this.octaveSteps[this.currentStep] || 0;
                    if (octaveValue === 1) {
                        playbackRate *= 2;
                        sampleLength /= 2;
                    } else if (octaveValue === -1) {
                        playbackRate *= 0.5;
                        sampleLength *= 2;
                    }

                    // Apply pitch settings
                    const stepPitch = (this.pitchPattern[track] && this.pitchPattern[track][this.currentStep]) || 0;
                    const trackChromaticPitch = this.chromaticPitch[track] || 0;
                    const masterPitchValue = this.masterPitch || 0;
                    
                    const totalChromaticPitch = trackChromaticPitch + masterPitchValue;
                    if (stepPitch !== 0 || totalChromaticPitch !== 0) {
                        const chromaticRate = Math.pow(2, Math.max(-2, Math.min(2, totalChromaticPitch)));
                        const broadRate = Math.pow(2, Math.max(-2, Math.min(2, stepPitch)));
                        
                        playbackRate *= chromaticRate * broadRate;
                        sampleLength /= chromaticRate * broadRate;
                    }

                    // Clamp values to safe ranges
                    playbackRate = Math.max(0.1, Math.min(8, playbackRate));
                    sampleLength = Math.max(0.01, Math.min(10, sampleLength));
                    
                    // Ensure we don't exceed buffer duration
                    const maxLength = (audioFile.duration - fileStartTime) / playbackRate;
                    sampleLength = Math.min(sampleLength, maxLength * 0.99);
                    
                    // Create player with stereo preservation
                    const player = new Tone.Player({
                        url: audioFile.buffer,
                        playbackRate: playbackRate,
                        fadeIn: 0.002,
                        fadeOut: 0.002
                    });
                    
                    // Create gain node for smooth fades
                    const fadeGain = new Tone.Gain(0);
                    
                    // Configure for stereo
                    try {
                        if (fadeGain.input) {
                            fadeGain.input.channelCount = 2;
                            fadeGain.input.channelCountMode = 'explicit';
                            fadeGain.input.channelInterpretation = 'speakers';
                        }
                    } catch (error) {
                        // Channel configuration not supported
                    }
                    
                    player.connect(fadeGain);
                    
                    // Connect to pan node
                    const outputNode = this.panNodes[track] || this.effects.volume;
                    if (outputNode) {
                        if (outputNode.input) {
                            fadeGain.connect(outputNode.input);
                        } else {
                            fadeGain.connect(outputNode);
                        }
                    } else {
                        return;
                    }

                    // Calculate fade times
                    const fadeTime = Math.min(0.003, sampleLength * 0.01);

                    const playerId = this.playerIdCounter++;
                    const endTime = scheduledTime + sampleLength;

                    // Store player info
                    this.activePlayers.set(playerId, {
                        player: player,
                        fadeGain: fadeGain,
                        endTime: endTime,
                        track: track,
                        startTime: scheduledTime
                    });

                    try {
                        // Ensure all timing values are valid and positive
                        const safeScheduledTime = Math.max(0, scheduledTime);
                        const safeFadeTime = Math.max(0.001, fadeTime);
                        const safeSampleLength = Math.max(0.01, sampleLength);
                        
                        // Schedule gain envelope with safe values
                        fadeGain.gain.setValueAtTime(0, safeScheduledTime);
                        fadeGain.gain.linearRampToValueAtTime(1, safeScheduledTime + safeFadeTime);
                        
                        // Only add fade out if sample is long enough
                        if (safeSampleLength > safeFadeTime * 2) {
                            const fadeOutStart = safeScheduledTime + safeSampleLength - safeFadeTime;
                            const fadeOutEnd = safeScheduledTime + safeSampleLength;
                            
                            // Ensure fade out times are valid
                            if (fadeOutStart > 0 && fadeOutEnd > fadeOutStart) {
                                fadeGain.gain.setValueAtTime(1, fadeOutStart);
                                fadeGain.gain.linearRampToValueAtTime(0, fadeOutEnd);
                            }
                        }

                        // Start and stop the player
                        player.start(scheduledTime, fileStartTime);
                        player.stop(scheduledTime + sampleLength);
                        
                    } catch (startError) {
                        this.activePlayers.delete(playerId);
                        this.playerCleanupQueue.push(() => {
                            try {
                                fadeGain.dispose();
                                player.dispose();
                            } catch (e) {
                                // Ignore disposal errors
                            }
                        });
                        return;
                    }

                    // Schedule cleanup
                    Tone.getTransport().schedule(() => {
                        this.activePlayers.delete(playerId);
                        this.playerCleanupQueue.push(() => {
                            try {
                                fadeGain.dispose();
                                player.dispose();
                            } catch (e) {
                                // Ignore disposal errors
                            }
                        });
                    }, endTime + 0.5);

                } catch (error) {
                    // Ignore track audio scheduling errors
                }
            }

            updateStepDisplay(step) {
                try {
                    // Clear previous highlights
                    const previousButtons = document.querySelectorAll('.step-button.current');
                    previousButtons.forEach(btn => {
                        btn.classList.remove('current');
                    });

                    // Highlight current step
                    const currentButtons = document.querySelectorAll(`[data-step="${step}"].step-button`);
                    currentButtons.forEach(btn => {
                        btn.classList.add('current');
                    });
                } catch (error) {
                    // Ignore step display errors
                }
            }

            clearStepDisplay() {
                try {
                    const currentButtons = document.querySelectorAll('.step-button.current');
                    currentButtons.forEach(btn => {
                        btn.classList.remove('current');
                    });
                } catch (error) {
                    // Ignore step display errors
                }
            }

            // === Sample Playback ===
            async playTrackSample(track) {
                const sample = this.samples[track];
                if (!sample || !this.audioFiles[sample.fileIndex]) {
                    this.updateStatus(`No sample in track ${track + 1}`, 'error', 3000);
                    return;
                }

                if (!this.state.audioStarted) {
                    this.updateStatus('Please click to activate audio system first', 'error', 3000);
                    return;
                }

                try {
                    const audioFile = this.audioFiles[sample.fileIndex];
                    
                    // Check if audio context is running
                    const context = Tone.getContext();
                    if (context.state !== 'running') {
                        await context.resume();
                    }
                    
                    // Calculate playback rate with pitch
                    let playbackRate = 1;
                    const trackChromaticPitch = this.chromaticPitch[track] || 0;
                    const masterPitchValue = this.masterPitch || 0;
                    const totalPitch = trackChromaticPitch + masterPitchValue;
                    
                    if (totalPitch !== 0) {
                        playbackRate = Math.pow(2, Math.max(-2, Math.min(2, totalPitch)));
                    }
                    
                    // Create player for preview
                    const player = new Tone.Player({
                        url: audioFile.buffer,
                        playbackRate: playbackRate,
                        fadeIn: 0.002,
                        fadeOut: 0.002
                    });
                    
                    // Create fade gain
                    const fadeGain = new Tone.Gain(1);
                    
                    // Configure for stereo
                    try {
                        if (fadeGain.input) {
                            fadeGain.input.channelCount = 2;
                            fadeGain.input.channelCountMode = 'explicit';
                            fadeGain.input.channelInterpretation = 'speakers';
                        }
                    } catch (error) {
                        // Channel configuration not supported
                    }
                    
                    player.connect(fadeGain);
                    
                    // Connect to output
                    const outputNode = this.panNodes[track] || this.effects.volume;
                    if (outputNode) {
                        if (outputNode.input) {
                            fadeGain.connect(outputNode.input);
                        } else {
                            fadeGain.connect(outputNode);
                        }
                    } else {
                        fadeGain.toDestination();
                    }
                    
                    const sampleLength = Math.max(0.01, sample.length / 1000);
                    const startTime = Math.max(0, Math.min(audioFile.duration - 0.01, sample.startTime));
                    
                    // Play immediately
                    const now = Tone.now();
                    player.start(now, startTime);
                    player.stop(now + sampleLength);

                    // Schedule cleanup
                    setTimeout(() => {
                        try {
                            fadeGain.dispose();
                            player.dispose();
                        } catch (e) {
                            // Ignore disposal errors
                        }
                    }, Math.max(500, (sampleLength + 0.5) * 1000));

                } catch (error) {
                    this.updateStatus('Sample playback error: ' + error.message, 'error', 3000);
                }
            }

            // === Pattern Operations ===
            clearPattern() {
                this.pattern = this.createDiagonalPattern();
                this.pitchPattern = this.createPatternArray(this.sequencerLength);
                this.chromaticPitch = Array(16).fill(0);
                this.panValues = Array(16).fill(0);
                this.octaveSteps = Array(this.sequencerLength).fill(0);
                this.masterPitch = 0;
                
                // Reset pan nodes
                this.panNodes.forEach((node, i) => {
                    if (node && node.setPan) {
                        try {
                            node.setPan(0);
                        } catch (error) {
                            // Ignore pan reset errors
                        }
                    }
                });
                
                this.updatePatternDisplay();
                this.updateAllSliders();
                this.updateStatus('Pattern cleared', 'success', 2000);
            }

            allClearPattern() {
                this.pattern = this.createPatternArray(this.sequencerLength);
                this.pitchPattern = this.createPatternArray(this.sequencerLength);
                this.chromaticPitch = Array(16).fill(0);
                this.panValues = Array(16).fill(0);
                this.octaveSteps = Array(this.sequencerLength).fill(0);
                this.masterPitch = 0;
                
                // Reset pan nodes
                this.panNodes.forEach((node, i) => {
                    if (node && node.setPan) {
                        try {
                            node.setPan(0);
                        } catch (error) {
                            // Ignore pan reset errors
                        }
                    }
                });
                
                this.updatePatternDisplay();
                this.updateAllSliders();
                this.updateStatus('All patterns cleared', 'success', 2000);
            }

            pitchClearPattern() {
                this.chromaticPitch = Array(16).fill(0);
                this.pitchPattern = this.createPatternArray(this.sequencerLength);
                this.octaveSteps = Array(this.sequencerLength).fill(0);
                this.masterPitch = 0;
                this.updatePatternDisplay();
                this.updateAllSliders();
                this.updateStatus('Pitch cleared', 'success', 2000);
            }
            
            panClearPattern() {
                this.panValues = Array(16).fill(0);
                
                this.panNodes.forEach((node, i) => {
                    if (node && node.setPan) {
                        try {
                            node.setPan(0);
                        } catch (error) {
                            // Ignore pan reset errors
                        }
                    }
                });
                
                this.updatePanDisplay();
                this.updateStatus('Pan cleared', 'success', 2000);
            }

            shiftPatternLeft() {
                if (this.sequencerLength < 2) return;
                
                for (let track = 0; track < 16; track++) {
                    if (this.pattern[track] && this.pattern[track].length >= this.sequencerLength) {
                        const firstElement = this.pattern[track].shift();
                        this.pattern[track].push(firstElement || false);
                        
                        const firstPitch = this.pitchPattern[track].shift();
                        this.pitchPattern[track].push(firstPitch || 0);
                    }
                }
                
                if (this.octaveSteps.length >= this.sequencerLength) {
                    const firstOctave = this.octaveSteps.shift();
                    this.octaveSteps.push(firstOctave || 0);
                }
                
                this.updatePatternDisplay();
                this.updateStatus('Pattern shifted left', 'success', 1000);
            }

            shiftPatternRight() {
                if (this.sequencerLength < 2) return;
                
                for (let track = 0; track < 16; track++) {
                    if (this.pattern[track] && this.pattern[track].length >= this.sequencerLength) {
                        const lastElement = this.pattern[track].pop();
                        this.pattern[track].unshift(lastElement || false);
                        
                        const lastPitch = this.pitchPattern[track].pop();
                        this.pitchPattern[track].unshift(lastPitch || 0);
                    }
                }
                
                if (this.octaveSteps.length >= this.sequencerLength) {
                    const lastOctave = this.octaveSteps.pop();
                    this.octaveSteps.unshift(lastOctave || 0);
                }
                
                this.updatePatternDisplay();
                this.updateStatus('Pattern shifted right', 'success', 1000);
            }

            shiftPatternUp() {
                const firstTrackPattern = this.pattern[0] ? [...this.pattern[0]] : Array(this.sequencerLength).fill(false);
                const firstTrackPitch = this.pitchPattern[0] ? [...this.pitchPattern[0]] : Array(this.sequencerLength).fill(0);
                
                for (let track = 0; track < 15; track++) {
                    this.pattern[track] = this.pattern[track + 1] ? [...this.pattern[track + 1]] : Array(this.sequencerLength).fill(false);
                    this.pitchPattern[track] = this.pitchPattern[track + 1] ? [...this.pitchPattern[track + 1]] : Array(this.sequencerLength).fill(0);
                }
                
                this.pattern[15] = firstTrackPattern;
                this.pitchPattern[15] = firstTrackPitch;
                
                // Also shift pan and chromatic values
                const firstPan = this.panValues[0];
                const firstChromatic = this.chromaticPitch[0];
                
                for (let i = 0; i < 15; i++) {
                    this.panValues[i] = this.panValues[i + 1];
                    this.chromaticPitch[i] = this.chromaticPitch[i + 1];
                }
                
                this.panValues[15] = firstPan;
                this.chromaticPitch[15] = firstChromatic;
                
                this.updatePatternDisplay();
                this.updateAllSliders();
                this.updateStatus('Pattern shifted up', 'success', 1000);
            }

            shiftPatternDown() {
                const lastTrackPattern = this.pattern[15] ? [...this.pattern[15]] : Array(this.sequencerLength).fill(false);
                const lastTrackPitch = this.pitchPattern[15] ? [...this.pitchPattern[15]] : Array(this.sequencerLength).fill(0);
                
                for (let track = 15; track > 0; track--) {
                    this.pattern[track] = this.pattern[track - 1] ? [...this.pattern[track - 1]] : Array(this.sequencerLength).fill(false);
                    this.pitchPattern[track] = this.pitchPattern[track - 1] ? [...this.pitchPattern[track - 1]] : Array(this.sequencerLength).fill(0);
                }
                
                this.pattern[0] = lastTrackPattern;
                this.pitchPattern[0] = lastTrackPitch;
                
                // Also shift pan and chromatic values
                const lastPan = this.panValues[15];
                const lastChromatic = this.chromaticPitch[15];
                
                for (let i = 15; i > 0; i--) {
                    this.panValues[i] = this.panValues[i - 1];
                    this.chromaticPitch[i] = this.chromaticPitch[i - 1];
                }
                
                this.panValues[0] = lastPan;
                this.chromaticPitch[0] = lastChromatic;
                
                this.updatePatternDisplay();
                this.updateAllSliders();
                this.updateStatus('Pattern shifted down', 'success', 1000);
            }

            randomPattern() {
                this.pattern = this.createPatternArray(this.sequencerLength);
                
                // Create random pattern with only one sound per step
                for (let step = 0; step < this.sequencerLength; step++) {
                    // 70% chance of having a sound on this step, 30% chance of silence
                    if (Math.random() < 0.7) {
                        // Select only one random track for this step
                        const randomTrack = Math.floor(Math.random() * 16);
                        this.pattern[randomTrack][step] = true;
                    }
                }
                
                // Random octave shifts
                for (let step = 0; step < this.sequencerLength; step++) {
                    const rand = Math.random();
                    if (rand < 0.1) {
                        this.octaveSteps[step] = 1;
                    } else if (rand < 0.2) {
                        this.octaveSteps[step] = -1;
                    } else {
                        this.octaveSteps[step] = 0;
                    }
                }
                
                this.updatePatternDisplay();
                this.updateStatus('Random pattern generated', 'success', 2000);
            }

            updatePatternDisplay() {
                try {
                    // Clear all active states
                    document.querySelectorAll('.step-button').forEach(btn => {
                        btn.classList.remove('active', 'pitch-high', 'pitch-low');
                    });

                    // Update step buttons
                    for (let track = 0; track < 16; track++) {
                        for (let step = 0; step < this.sequencerLength; step++) {
                            if (this.pattern[track] && this.pattern[track][step]) {
                                const button = document.querySelector(`[data-track="${track}"][data-step="${step}"]`);
                                if (button) {
                                    button.classList.add('active');
                                }
                            }
                            
                            this.updateStepPitchDisplay(track, step);
                        }
                    }

                    // Update octave buttons
                    for (let step = 0; step < this.sequencerLength; step++) {
                        this.updateOctaveButtonDisplay(step);
                    }
                    
                    // Update sliders
                    this.updateAllSliders();
                } catch (error) {
                    // Ignore pattern display errors
                }
            }

            updateAllSliders() {
                // Update pitch sliders
                for (let track = 0; track < 16; track++) {
                    const slider = document.querySelector(`input[data-track="${track}"].chromatic-slider`);
                    if (slider) {
                        const sliderValue = Math.round((this.chromaticPitch[track] * 12) + 12);
                        slider.value = Math.max(0, Math.min(24, sliderValue));
                        this.updatePitchValueDisplay(track, slider.value);
                    }
                }
                
                // Update pan sliders
                this.updatePanDisplay();
                
                // Update master pitch
                this.updateMasterPitchDisplay();
            }
            
            updatePanDisplay() {
                for (let track = 0; track < 16; track++) {
                    const panSlider = document.querySelector(`input[data-track="${track}"].pan-slider`);
                    if (panSlider) {
                        const sliderValue = Math.round(this.panValues[track] * 100);
                        panSlider.value = Math.max(-100, Math.min(100, sliderValue));
                        this.updatePanValueDisplay(track, panSlider.value);
                    }
                }
            }

            updateMasterPitchDisplay() {
                const slider = this.safelyGetElement('masterPitchSlider');
                if (slider) {
                    const sliderValue = Math.round((this.masterPitch * 12) + 12);
                    slider.value = Math.max(0, Math.min(24, sliderValue));
                }
                
                const display = this.safelyGetElement('master-pitch-value');
                if (display) {
                    const semitones = Math.round(this.masterPitch * 12);
                    display.textContent = semitones > 0 ? `+${semitones}` : String(semitones);
                }
                
                // Update all track pitch displays
                for (let track = 0; track < 16; track++) {
                    const trackSlider = document.querySelector(`input[data-track="${track}"].chromatic-slider`);
                    if (trackSlider) {
                        this.updatePitchValueDisplay(track, trackSlider.value);
                    }
                }
            }

            // === Download Functions ===
            async downloadTrackSample(track) {
                const sample = this.samples[track];
                if (!sample || !this.audioFiles[sample.fileIndex]) {
                    this.updateStatus(`No sample in track ${track + 1}`, 'error', 3000);
                    return;
                }

                try {
                    this.showLoading(true, `Preparing download for track ${track + 1}...`);
                    
                    const audioFile = this.audioFiles[sample.fileIndex];
                    const sampleBuffer = await this.extractSampleBuffer(audioFile.buffer, sample);
                    
                    const wavBlob = await this.audioBufferToWav(sampleBuffer);
                    const filename = this.generateSampleFilename(audioFile.name, track, sample);
                    
                    this.downloadFile(wavBlob, filename);
                    this.updateStatus(`Downloaded: ${filename}`, 'success', 3000);
                    
                } catch (error) {
                    this.updateStatus(`Failed to download track ${track + 1}`, 'error', 3000);
                } finally {
                    this.showLoading(false);
                }
            }

            async downloadAllSamplesAsZip() {
                if (this.samples.length === 0) {
                    this.updateStatus('No samples to download', 'error', 3000);
                    return;
                }

                if (typeof JSZip === 'undefined') {
                    this.updateStatus('ZIP library not available. Please check your internet connection.', 'error');
                    return;
                }

                try {
                    this.showLoading(true, 'Creating ZIP file...');
                    
                    const zip = new JSZip();
                    let addedFiles = 0;
                    let failedFiles = 0;
                    
                    // Process samples in batches
                    const processBatch = async (startIdx, batchSize) => {
                        const endIdx = Math.min(startIdx + batchSize, 16);
                        
                        for (let track = startIdx; track < endIdx; track++) {
                            const sample = this.samples[track];
                            if (!sample || !this.audioFiles[sample.fileIndex]) continue;

                            this.showLoading(true, `Processing sample ${track + 1}/16...`);
                            
                            try {
                                const audioFile = this.audioFiles[sample.fileIndex];
                                const sampleBuffer = await this.extractSampleBuffer(audioFile.buffer, sample);
                                const wavBlob = await this.audioBufferToWav(sampleBuffer);
                                const filename = this.generateSampleFilename(audioFile.name, track, sample);
                                
                                zip.file(filename, wavBlob);
                                addedFiles++;
                            } catch (error) {
                                failedFiles++;
                            }
                        }
                        
                        // Process next batch
                        if (endIdx < 16) {
                            await new Promise(resolve => setTimeout(resolve, 10));
                            await processBatch(endIdx, batchSize);
                        }
                    };
                    
                    // Process in batches of 4
                    await processBatch(0, 4);

                    if (addedFiles === 0) {
                        throw new Error('No valid samples to add to ZIP');
                    }

                    this.showLoading(true, 'Compressing ZIP file...');
                    const zipBlob = await zip.generateAsync({
                        type: 'blob',
                        compression: 'DEFLATE',
                        compressionOptions: { level: 6 }
                    });
                    
                    const timestamp = this.generateTimestamp();
                    const zipFilename = `sound_collage_samples_${timestamp}.zip`;
                    
                    this.downloadFile(zipBlob, zipFilename);
                    
                    let message = `Downloaded: ${zipFilename} (${addedFiles} samples)`;
                    if (failedFiles > 0) {
                        message += ` - ${failedFiles} failed`;
                    }
                    this.updateStatus(message, 'success', 5000);
                    
                } catch (error) {
                    this.updateStatus('Failed to create ZIP file: ' + error.message, 'error');
                } finally {
                    this.showLoading(false);
                }
            }

            async extractSampleBuffer(sourceBuffer, sample) {
                const sampleRate = sourceBuffer.sampleRate;
                const startSample = Math.max(0, Math.floor(sample.startTime * sampleRate));
                const lengthInSamples = Math.max(1, Math.floor((sample.length / 1000) * sampleRate));
                
                const actualLength = Math.min(lengthInSamples, sourceBuffer.length - startSample);
                
                if (actualLength <= 0) {
                    throw new Error('Invalid sample boundaries');
                }
                
                try {
                    // Create offline context for better performance
                    const offlineContext = new OfflineAudioContext(
                        sourceBuffer.numberOfChannels,
                        actualLength,
                        sampleRate
                    );
                    
                    const sampleBuffer = offlineContext.createBuffer(
                        sourceBuffer.numberOfChannels,
                        actualLength,
                        sampleRate
                    );
                    
                    // Copy audio data preserving all channels
                    for (let channel = 0; channel < sourceBuffer.numberOfChannels; channel++) {
                        const sourceData = sourceBuffer.getChannelData(channel);
                        const sampleData = sampleBuffer.getChannelData(channel);
                        
                        for (let i = 0; i < actualLength; i++) {
                            const sourceIndex = startSample + i;
                            sampleData[i] = sourceIndex < sourceData.length ? sourceData[sourceIndex] : 0;
                        }
                    }
                    
                    return sampleBuffer;
                } catch (error) {
                    // Fallback to AudioBuffer constructor
                    const sampleBuffer = new AudioBuffer({
                        numberOfChannels: sourceBuffer.numberOfChannels,
                        length: actualLength,
                        sampleRate: sampleRate
                    });
                    
                    for (let channel = 0; channel < sourceBuffer.numberOfChannels; channel++) {
                        const sourceData = sourceBuffer.getChannelData(channel);
                        const sampleData = sampleBuffer.getChannelData(channel);
                        
                        for (let i = 0; i < actualLength; i++) {
                            const sourceIndex = startSample + i;
                            sampleData[i] = sourceIndex < sourceData.length ? sourceData[sourceIndex] : 0;
                        }
                    }
                    
                    return sampleBuffer;
                }
            }

            generateSampleFilename(originalName, track, sample) {
                const baseName = originalName.replace(/\.[^/.]+$/, '').replace(/[^a-zA-Z0-9]/g, '_');
                const shortName = baseName.length > 8 ? baseName.substring(0, 8) : baseName;
                const trackNum = String(track + 1).padStart(2, '0');
                const lengthMs = Math.floor(sample.length);
                return `track${trackNum}_${shortName}_${lengthMs}ms.wav`;
            }

            generateTimestamp() {
                const now = new Date();
                return [
                    now.getFullYear(),
                    String(now.getMonth() + 1).padStart(2, '0'),
                    String(now.getDate()).padStart(2, '0')
                ].join('') + '_' + [
                    String(now.getHours()).padStart(2, '0'),
                    String(now.getMinutes()).padStart(2, '0'),
                    String(now.getSeconds()).padStart(2, '0')
                ].join('');
            }

            downloadFile(blob, filename) {
                try {
                    const url = URL.createObjectURL(blob);
                    const a = document.createElement('a');
                    a.style.display = 'none';
                    a.href = url;
                    a.download = filename;
                    document.body.appendChild(a);
                    
                    // Force download
                    a.click();
                    
                    // Cleanup
                    setTimeout(() => {
                        document.body.removeChild(a);
                        URL.revokeObjectURL(url);
                    }, 100);
                } catch (error) {
                    throw new Error('Failed to download file');
                }
            }

            // === Recording Functions ===
            async toggleRecording() {
                if (!this.state.audioStarted) {
                    this.updateStatus('Please activate audio system first', 'error', 3000);
                    return;
                }
                
                const recordBtn = this.safelyGetElement('recordBtn');
                
                if (!this.state.isRecording) {
                    const success = await this.startRecording();
                    if (success && recordBtn) {
                        recordBtn.textContent = '⏹ STOP REC';
                        recordBtn.classList.add('recording');
                    }
                } else {
                    await this.stopRecording();
                    if (recordBtn) {
                        recordBtn.textContent = '🔴 RECORD';
                        recordBtn.classList.remove('recording');
                    }
                }
            }

            async startRecording() {
                try {
                    if (!this.recordDestination || !this.recordDestination.stream) {
                        this.updateStatus('Recording not available in this browser', 'error');
                        return false;
                    }
                    
                    if (typeof MediaRecorder === 'undefined') {
                        this.updateStatus('MediaRecorder not supported in this browser', 'error');
                        return false;
                    }
                    
                    // Find supported mime type
                    const mimeTypes = [
                        'audio/webm;codecs=opus',
                        'audio/webm',
                        'audio/ogg;codecs=opus',
                        'audio/mp4'
                    ];
                    
                    let supportedMimeType = null;
                    for (const mimeType of mimeTypes) {
                        if (MediaRecorder.isTypeSupported(mimeType)) {
                            supportedMimeType = mimeType;
                            break;
                        }
                    }
                    
                    if (!supportedMimeType) {
                        this.updateStatus('No supported recording formats in this browser', 'error');
                        return false;
                    }
                    
                    this.recordedChunks = [];
                    this.mediaRecorder = new MediaRecorder(this.recordDestination.stream, {
                        mimeType: supportedMimeType,
                        audioBitsPerSecond: 128000
                    });
                    
                    this.mediaRecorder.ondataavailable = (event) => {
                        if (event.data && event.data.size > 0) {
                            this.recordedChunks.push(event.data);
                        }
                    };
                    
                    this.mediaRecorder.onstop = () => {
                        this.saveRecording();
                    };
                    
                    this.mediaRecorder.onerror = (event) => {
                        this.updateStatus('Recording error', 'error', 3000);
                        this.state.isRecording = false;
                        
                        const recordBtn = this.safelyGetElement('recordBtn');
                        if (recordBtn) {
                            recordBtn.textContent = '🔴 RECORD';
                            recordBtn.classList.remove('recording');
                        }
                    };
                    
                    this.mediaRecorder.start(100); // Record in 100ms chunks
                    this.state.isRecording = true;
                    
                    this.updateStatus('Recording...', 'loading');
                    return true;
                    
                } catch (error) {
                    this.updateStatus('Recording failed: ' + error.message, 'error');
                    this.state.isRecording = false;
                    return false;
                }
            }

            async stopRecording() {
                if (this.mediaRecorder && this.mediaRecorder.state !== 'inactive') {
                    try {
                        this.mediaRecorder.stop();
                        this.state.isRecording = false;
                        this.updateStatus('Processing recording...', 'loading');
                    } catch (error) {
                        this.updateStatus('Failed to stop recording', 'error', 3000);
                        this.state.isRecording = false;
                    }
                }
            }

            async saveRecording() {
                if (this.recordedChunks.length === 0) {
                    this.updateStatus('No recording data', 'error', 3000);
                    return;
                }
                
                try {
                    const recordedBlob = new Blob(this.recordedChunks, { 
                        type: this.recordedChunks[0].type || 'audio/webm'
                    });
                    
                    let finalBlob;
                    let filename;
                    
                    // Try to convert to WAV for better compatibility
                    try {
                        this.showLoading(true, 'Converting recording to WAV...');
                        const audioContext = new (window.AudioContext || window.webkitAudioContext)();
                        const arrayBuffer = await recordedBlob.arrayBuffer();
                        const audioBuffer = await audioContext.decodeAudioData(arrayBuffer);
                        audioContext.close();
                        
                        finalBlob = await this.audioBufferToWav(audioBuffer);
                        filename = `sound_collage_recording_${this.generateTimestamp()}.wav`;
                    } catch (conversionError) {
                        finalBlob = recordedBlob;
                        const extension = recordedBlob.type.includes('webm') ? 'webm' : 
                                         recordedBlob.type.includes('mp4') ? 'mp4' : 
                                         recordedBlob.type.includes('ogg') ? 'ogg' : 'audio';
                        filename = `sound_collage_recording_${this.generateTimestamp()}.${extension}`;
                    }
                    
                    this.downloadFile(finalBlob, filename);
                    this.updateStatus(`Recording saved: ${filename}`, 'success', 5000);
                    
                } catch (error) {
                    this.updateStatus('Failed to save recording: ' + error.message, 'error');
                } finally {
                    this.recordedChunks = [];
                    this.showLoading(false);
                }
            }

            // === WAV Conversion with Stereo Support ===
            async audioBufferToWav(buffer) {
                return new Promise((resolve, reject) => {
                    try {
                        // Preserve stereo information - support up to 2 channels for WAV
                        const numberOfChannels = Math.min(buffer.numberOfChannels, 2);
                        const length = buffer.length * numberOfChannels * 2 + 44;
                        const arrayBuffer = new ArrayBuffer(length);
                        const view = new DataView(arrayBuffer);
                        let pos = 0;

                        // Helper functions
                        const setUint16 = (data) => {
                            view.setUint16(pos, data, true);
                            pos += 2;
                        };

                        const setUint32 = (data) => {
                            view.setUint32(pos, data, true);
                            pos += 4;
                        };

                        // WAV header
                        setUint32(0x46464952); // "RIFF"
                        setUint32(length - 8); // file length - 8
                        setUint32(0x45564157); // "WAVE"

                        // fmt chunk
                        setUint32(0x20746d66); // "fmt " chunk
                        setUint32(16); // length = 16
                        setUint16(1); // PCM format
                        setUint16(numberOfChannels); // Stereo (2) or Mono (1)
                        setUint32(buffer.sampleRate);
                        setUint32(buffer.sampleRate * numberOfChannels * 2); // byte rate
                        setUint16(numberOfChannels * 2); // block align
                        setUint16(16); // bits per sample

                        // data chunk
                        setUint32(0x61746164); // "data" chunk
                        setUint32(length - pos - 4); // chunk length

                        // Prepare channels for interleaving
                        const channels = [];
                        for (let i = 0; i < numberOfChannels; i++) {
                            if (i < buffer.numberOfChannels) {
                                channels.push(buffer.getChannelData(i));
                            } else {
                                // If we need more channels than available, duplicate the last channel
                                channels.push(buffer.getChannelData(buffer.numberOfChannels - 1));
                            }
                        }

                        // Write interleaved PCM samples (preserves stereo imaging)
                        let offset = 0;
                        while (offset < buffer.length) {
                            for (let i = 0; i < numberOfChannels; i++) {
                                const sample = Math.max(-1, Math.min(1, channels[i][offset] || 0));
                                const intSample = sample < 0 ? sample * 0x8000 : sample * 0x7FFF;
                                view.setInt16(pos, intSample, true);
                                pos += 2;
                            }
                            offset++;
                            
                            // Yield periodically for large files
                            if (offset % 10000 === 0) {
                                // Allow UI to update
                                const progress = Math.round((offset / buffer.length) * 100);
                                this.showLoading(true, `Converting to WAV... ${progress}%`);
                            }
                        }

                        resolve(new Blob([arrayBuffer], { type: 'audio/wav' }));
                    } catch (error) {
                        reject(new Error('WAV conversion failed: ' + error.message));
                    }
                });
            }

            // === Cleanup ===
            destroy() {
                this.state.isDestroying = true;
                
                try {
                    // Stop all playback
                    this.stopSequencer();
                    
                    // Clean up audio
                    this.cleanupPlayers();
                    this.cleanupAudio();
                    
                    // Remove event listeners
                    for (const [key, handler] of this.eventListeners) {
                        const [elementId, event] = key.split('-');
                        const element = document.getElementById(elementId);
                        if (element) {
                            element.removeEventListener(event, handler);
                        }
                    }
                    this.eventListeners.clear();
                    
                    // Stop recording if active
                    if (this.mediaRecorder && this.mediaRecorder.state !== 'inactive') {
                        try {
                            this.mediaRecorder.stop();
                        } catch (e) {
                            // Ignore recording stop errors
                        }
                    }
                    
                    // Clear pending UI updates
                    this.pendingUIUpdates.clear();
                    
                    // Clear all intervals and timeouts
                    const highestId = setTimeout(() => {}, 0);
                    for (let i = 0; i < highestId; i++) {
                        clearTimeout(i);
                    }
                    
                } catch (error) {
                    // Ignore cleanup errors
                }
            }
        }

        // === Global Setup ===
        let app;

        // Initialize when DOM is ready
        document.addEventListener('DOMContentLoaded', () => {
            try {
                // Check for required dependencies
                if (typeof Tone === 'undefined') {
                    throw new Error('Tone.js library failed to load. Please check your internet connection.');
                }
                
                if (typeof JSZip === 'undefined') {
                    // JSZip not loaded warning handled later when needed
                }
                
                // Create app instance
                app = new SoundCollageSequencer();
                window.app = app; // Make globally available for debugging
                
                // Setup keyboard shortcuts
                setupKeyboardShortcuts();
                
            } catch (error) {
                const statusElement = document.getElementById('status');
                if (statusElement) {
                    statusElement.textContent = 'Initialization failed: ' + error.message;
                    statusElement.className = 'status error';
                }
            }
        });

        // Keyboard shortcuts
        function setupKeyboardShortcuts() {
            document.addEventListener('keydown', (e) => {
                if (!app || !app.state.isInitialized || app.state.isDestroying) return;
                
                // Skip if typing in input fields
                if (document.activeElement && (
                    document.activeElement.tagName === 'INPUT' ||
                    document.activeElement.tagName === 'TEXTAREA' ||
                    document.activeElement.contentEditable === 'true'
                )) {
                    return;
                }
                
                // Prevent default for shortcuts
                const shortcuts = ['Space', 'KeyR', 'KeyM', 'KeyS', 'KeyN'];
                if (shortcuts.includes(e.code) && !e.metaKey && !e.ctrlKey && !e.altKey) {
                    e.preventDefault();
                }
                
                try {
                    switch(e.code) {
                        case 'Space':
                            app.toggleSequencer();
                            break;
                        case 'KeyS':
                            app.stopSequencer();
                            break;
                        case 'KeyR':
                            app.toggleRecording();
                            break;
                        case 'KeyM':
                            app.toggleMetronome();
                            break;
                        case 'KeyN':
                            app.regenerateSamples();
                            break;
                        case 'ArrowLeft':
                            if (e.shiftKey) app.shiftPatternLeft();
                            break;
                        case 'ArrowRight':
                            if (e.shiftKey) app.shiftPatternRight();
                            break;
                        case 'ArrowUp':
                            if (e.shiftKey) app.shiftPatternUp();
                            break;
                        case 'ArrowDown':
                            if (e.shiftKey) app.shiftPatternDown();
                            break;
                    }
                } catch (error) {
                    // Ignore keyboard shortcut errors
                }
            });
        }

        // Enhanced error handling
        window.addEventListener('error', (e) => {
            if (app && !app.state.isDestroying) {
                app.trackError();
                if (e.error && e.error.message && e.error.message.includes('Tone')) {
                    app.updateStatus('Audio error - try refreshing the page', 'error');
                }
            }
        });

        window.addEventListener('unhandledrejection', (e) => {
            if (app && !app.state.isDestroying) {
                app.trackError();
            }
        });

        // Cleanup on page unload
        window.addEventListener('beforeunload', () => {
            if (app) {
                app.destroy();
            }
        });

        // Handle visibility change
        document.addEventListener('visibilitychange', () => {
            if (app && app.state.isPlaying) {
                if (document.hidden) {
                    // Tab hidden - playback continues
                } else {
                    // Tab visible - resuming normal operation
                    // Ensure transport is still running
                    try {
                        const transport = Tone.getTransport();
                        if (transport.state === 'stopped') {
                            app.startSequencer();
                        }
                    } catch (error) {
                        // Ignore visibility change errors
                    }
                }
            }
        });

        // Handle online/offline
        window.addEventListener('online', () => {
            if (app) {
                app.updateStatus('Connection restored', 'success', 3000);
            }
        });

        window.addEventListener('offline', () => {
            if (app) {
                app.updateStatus('Connection lost - some features may be unavailable', 'error');
            }
        });

        // Prevent accidental navigation
        window.addEventListener('beforeunload', (e) => {
            if (app && (app.state.isPlaying || app.state.isRecording)) {
                e.preventDefault();
                e.returnValue = 'Are you sure you want to leave? Audio playback or recording will be stopped.';
                return e.returnValue;
            }
        });

        // Debug helper
        window.debugApp = function() {
            if (!app) {
                return;
            }
            
            return {
                state: app.state,
                audioFiles: app.audioFiles.length,
                samples: app.samples.length,
                activePlayers: app.activePlayers.size,
                bpm: app.bpm,
                sequencerLength: app.sequencerLength,
                performanceMetrics: app.performanceMetrics
            };
        };

    </script>
</body>
</html>
