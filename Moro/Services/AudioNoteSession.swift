import Foundation
import AVFoundation
import Observation

@MainActor @Observable
final class AudioNoteSession {
    var recording=false
    var playing=false
    var elapsed:TimeInterval=0
    var clip:Data?
    var error:String?
    private var recorder:AVAudioRecorder?
    private var player:AVAudioPlayer?
    private var temporaryURL:URL?
    func begin(limit:TimeInterval) async {
        guard await AVAudioApplication.requestRecordPermission() else { error="Allow microphone access in Settings to record a message.";return }
        do {
            stopPlayback()
            let session=AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord,mode:.default,options:[.defaultToSpeaker]);try session.setActive(true)
            let url=URL.temporaryDirectory.appending(path:UUID().uuidString+".m4a");temporaryURL=url
            recorder=try AVAudioRecorder(url:url,settings:[AVFormatIDKey:kAudioFormatMPEG4AAC,AVSampleRateKey:44100,AVNumberOfChannelsKey:1,AVEncoderAudioQualityKey:AVAudioQuality.high.rawValue])
            guard recorder?.record(forDuration:limit)==true else { throw CocoaError(.fileWriteUnknown) }
            recording=true;elapsed=0
        }catch{self.error=error.localizedDescription}
    }
    func end() {
        guard recorder != nil else { return }
        recorder?.stop();recording=false
        do { if let url=temporaryURL { clip=try Data(contentsOf:url);try FileManager.default.removeItem(at:url) } }
        catch { self.error=error.localizedDescription }
        recorder=nil;temporaryURL=nil
        try? AVAudioSession.sharedInstance().setActive(false,options:.notifyOthersOnDeactivation)
    }
    func toggle(_ data:Data) {
        if playing { stopPlayback();return }
        do {
            let s=AVAudioSession.sharedInstance();try s.setCategory(.playback,mode:.spokenAudio,options:[.duckOthers]);try s.setActive(true)
            player=try AVAudioPlayer(data:data);playing=player?.play()==true
        } catch { self.error=error.localizedDescription }
    }
    func tick() {
        if recording {
            elapsed=recorder?.currentTime ?? 0
            if recorder?.isRecording==false { end() }
        }
        if playing && player?.isPlaying==false { stopPlayback() }
    }
    func stopPlayback() { player?.stop();player=nil;playing=false;try? AVAudioSession.sharedInstance().setActive(false,options:.notifyOthersOnDeactivation) }
}
