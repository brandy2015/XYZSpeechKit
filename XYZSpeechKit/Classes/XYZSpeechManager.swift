//
//  XYZSpeechManager.swift
//  XYZSpeechKit
//
//  Created by zhangzihao on 2022/2/21.
//
 
import UIKit
import Speech


@MainActor
public class XYZSpeechManager: NSObject {

    public enum XYZSpeechType: Int {
        case start
        case stop
        case finished
        case authDenied
    }

    public typealias XYZSpeechBlock = (_ speechType: XYZSpeechType, _ finalText: String?) -> Void
     
    
    public weak var parentVc: UIViewController!
    public var speechTask: SFSpeechRecognitionTask?
    // 声音处理器
    public var speechRecognizer: SFSpeechRecognizer?
    
    public static let share = XYZSpeechManager()
    
    public  var block: XYZSpeechBlock?
    
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var tapInstalled = false
    private var sessionID: UUID?
    private var authorizationID: UUID?
    public lazy var audioEngine = AVAudioEngine()

    private nonisolated static func forwardAudio(
        to request: SFSpeechAudioBufferRecognitionRequest
    ) -> AVAudioNodeTapBlock {
        { buffer, _ in request.append(buffer) }
    }

    public func XYZ_startSpeech(speechVc: UIViewController, langugeSimple: String, speechBlock: @escaping XYZSpeechBlock) {
        parentVc = speechVc
        block = speechBlock
        if sessionID != nil {
            XYZ_stopDictating()
            return
        }
        guard authorizationID == nil else { return }
        let id = UUID()
        authorizationID = id
        XYZ_checkmicroPhoneAuthorization { [weak self] microphoneGranted in
            guard let self, self.authorizationID == id else { return }
            guard microphoneGranted else {
                self.authorizationID = nil
                self.showAlert("您已取消授权使用麦克风，如果需要使用麦克风功能，可以到设置中重新开启！")
                self.XYZ_setCallBack(type: .authDenied, text: nil)
                return
            }
            self.XYZ_checkRecognizerAuthorization { [weak self] speechGranted in
                guard let self, self.authorizationID == id else { return }
                self.authorizationID = nil
                guard speechGranted else {
                    self.showAlert("您已取消授权使用语音识别，如果需要使用语音识别功能，可以到设置中重新开启！")
                    self.XYZ_setCallBack(type: .authDenied, text: nil)
                    return
                }
                self.speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: langugeSimple))
                guard self.speechRecognizer?.isAvailable == true else {
                    self.showAlert("抱歉，当前语音识别不可用")
                    return
                }
                self.XYZ_startDictating()
                if self.sessionID != nil { self.XYZ_setCallBack(type: .start, text: nil) }
            }
        }
    }
}

 
extension XYZSpeechManager: SFSpeechRecognitionTaskDelegate {
    
    public func XYZ_checkRecognizerAuthorization(recongStatus: @escaping (_ resType: Bool) -> Void) {
        let status = SFSpeechRecognizer.authorizationStatus()
        guard status == .notDetermined else { recongStatus(status == .authorized); return }
        Task { @MainActor in
            let granted = await withCheckedContinuation { continuation in
                SFSpeechRecognizer.requestAuthorization { @Sendable status in
                    continuation.resume(returning: status == .authorized)
                }
            }
            recongStatus(granted)
        }
    }

    public func XYZ_checkmicroPhoneAuthorization(authoStatus: @escaping (_ resultStatus: Bool) -> Void) {
        let status = AVCaptureDevice.authorizationStatus(for: .audio)
        guard status == .notDetermined else { authoStatus(status == .authorized); return }
        Task { @MainActor in
            authoStatus(await AVCaptureDevice.requestAccess(for: .audio))
        }
    }

    public func XYZ_startDictating() {
        guard sessionID == nil else { return }
        guard let recognizer = speechRecognizer, recognizer.isAvailable,
              SFSpeechRecognizer.authorizationStatus() == .authorized,
              AVCaptureDevice.authorizationStatus(for: .audio) == .authorized else {
            XYZ_setCallBack(type: .finished, text: nil)
            return
        }

        let node = audioEngine.inputNode
        let format = node.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else {
            XYZ_setCallBack(type: .finished, text: nil)
            return
        }

        let id = UUID()
        let request = SFSpeechAudioBufferRecognitionRequest()
        sessionID = id
        recognitionRequest = request
        speechTask = recognizer.recognitionTask(with: request) { @Sendable [weak self] result, error in
            let value = result?.bestTranscription.formattedString
            let hasError = error != nil
            let ended = hasError || result?.isFinal == true
            Task { @MainActor [weak self] in
                guard let self, self.sessionID == id else { return }
                if ended { self.tearDownRecording(cancelTask: hasError) }
                if value != nil || ended { self.XYZ_setCallBack(type: .finished, text: value) }
            }
        }
        node.installTap(onBus: 0, bufferSize: 1024, format: format, block: Self.forwardAudio(to: request))
        tapInstalled = true
        audioEngine.prepare()
        do { try audioEngine.start() }
        catch {
            tearDownRecording(cancelTask: true)
            XYZ_setCallBack(type: .finished, text: nil)
        }
    }

    public func XYZ_stopDictating() {
        authorizationID = nil
        tearDownRecording(cancelTask: true)
        XYZ_setCallBack(type: .stop, text: nil)
    }

    private func tearDownRecording(cancelTask: Bool) {
        sessionID = nil
        audioEngine.stop()
        if tapInstalled {
            audioEngine.inputNode.removeTap(onBus: 0)
            tapInstalled = false
        }
        recognitionRequest?.endAudio()
        if cancelTask { speechTask?.cancel() }
        recognitionRequest = nil
        speechTask = nil
    }

    public func XYZ_setCallBack(type: XYZSpeechType, text: String?) {
        if block != nil {
            block!(type, text)
        }
    }
    
    public func showAlert(_ message: String) {
        DispatchQueue.main.async {
            let alertVC = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            let firstAction = UIAlertAction(title: "知道了", style: .default, handler: {(action) in
            })
            let secondAction = UIAlertAction(title: "跳转设置", style: .default, handler: {(action) in
                self.Setting()
            })
            alertVC.addAction(secondAction)
            alertVC.addAction(firstAction)
            self.parentVc?.present(alertVC, animated: true, completion: nil)
        }
    }
    
    
    public func Setting()  {
        guard let Setting = URL(string: UIApplication.openSettingsURLString) else{return}
        DispatchQueue.main.async {
            UIApplication.shared.open(Setting, options: Dictionary(), completionHandler: nil)
        }
        
    }
}
