import vibrator from '@ohos.vibrator';
import audio from '@ohos.multimedia.audio';
import media from '@ohos.multimedia.media';
import { BusinessError } from '@ohos.base';
import { GameSettings } from '../model/GameSettings';
import resourceManager from '@ohos.resourceManager';
import common from '@ohos.app.ability.common';

export enum HapticType {
  LIGHT = 'light',
  MEDIUM = 'medium',
  HEAVY = 'heavy',
  SUCCESS = 'success',
  WARNING = 'warning',
  ERROR = 'error'
}

// ============ PCM Tone Generator ============
class ToneGenerator {
  private sampleRate: number = 22050;
  private audioRenderer: audio.AudioRenderer | null = null;
  private ready: boolean = false;

  async init(): Promise<void> {
    if (this.ready) {
      return;
    }

    try {
      const options: audio.AudioRendererOptions = {
        streamInfo: {
          samplingRate: audio.AudioSamplingRate.SAMPLE_RATE_22050,
          channels: audio.AudioChannel.CHANNEL_1,
          sampleFormat: audio.AudioSampleFormat.SAMPLE_FORMAT_S16LE,
          encodingType: audio.AudioEncodingType.ENCODING_TYPE_RAW
        },
        rendererInfo: {
          usage: audio.StreamUsage.STREAM_USAGE_GAME,
          rendererFlags: 0
        }
      };

      const renderer: audio.AudioRenderer = await new Promise<audio.AudioRenderer>(
        (resolve: Function, reject: Function) => {
          audio.createAudioRenderer(options, (err: BusinessError, r: audio.AudioRenderer) => {
            if (err) {
              reject(err);
            } else {
              resolve(r);
            }
          });
        }
      );

      await new Promise<void>((resolve: Function, reject: Function) => {
        renderer.start((err: BusinessError) => {
          if (err) {
            reject(err);
          } else {
            resolve();
          }
        });
      });

      this.audioRenderer = renderer;
      this.ready = true;
      console.info('[Sound] ToneGenerator ready');
    } catch (err) {
      this.ready = false;
      console.error('[Sound] ToneGenerator init failed: ' + JSON.stringify(err));
    }
  }

  isReady(): boolean {
    return this.ready && this.audioRenderer !== null;
  }

  playTone(frequency: number, durationMs: number, volume: number): void {
    if (!this.isReady() || !this.audioRenderer) {
      return;
    }
    const buffer: ArrayBuffer = this.makeTone(frequency, durationMs, volume);
    this.write(buffer);
  }

  playSweep(startFreq: number, endFreq: number, durationMs: number, volume: number): void {
    if (!this.isReady() || !this.audioRenderer) {
      return;
    }
    const buffer: ArrayBuffer = this.makeSweep(startFreq, endFreq, durationMs, volume);
    this.write(buffer);
  }

  playChord(frequencies: number[], durationMs: number, volume: number): void {
    if (!this.isReady() || !this.audioRenderer) {
      return;
    }
    const buffer: ArrayBuffer = this.makeChord(frequencies, durationMs, volume);
    this.write(buffer);
  }

  playSequence(notes: Array<[number, number]>, volume: number): void {
    if (!this.isReady() || !this.audioRenderer) {
      return;
    }
    const buffer: ArrayBuffer = this.makeSequence(notes, volume);
    this.write(buffer);
  }

  private write(buffer: ArrayBuffer): void {
    if (!this.audioRenderer) {
      return;
    }
    try {
      this.audioRenderer.write(buffer, (err: BusinessError) => {
        // ignore
      });
    } catch (e) {
      // ignore
    }
  }

  private makeTone(freq: number, ms: number, vol: number): ArrayBuffer {
    const count: number = Math.floor(this.sampleRate * ms / 1000);
    const buf: ArrayBuffer = new ArrayBuffer(count * 2);
    const v: DataView = new DataView(buf);
    for (let i: number = 0; i < count; i++) {
      const t: number = i / this.sampleRate;
      const s: number = Math.sin(2 * Math.PI * freq * t) * vol * 0.6;
      const env: number = this.envelope(i, count, 0.03, 0.08);
      const val: number = Math.floor(s * env * 32767);
      v.setInt16(i * 2, val, true);
    }
    return buf;
  }

  private makeSweep(f1: number, f2: number, ms: number, vol: number): ArrayBuffer {
    const count: number = Math.floor(this.sampleRate * ms / 1000);
    const buf: ArrayBuffer = new ArrayBuffer(count * 2);
    const v: DataView = new DataView(buf);
    for (let i: number = 0; i < count; i++) {
      const p: number = i / count;
      const freq: number = f1 + (f2 - f1) * p;
      const t: number = i / this.sampleRate;
      const s: number = Math.sin(2 * Math.PI * freq * t) * vol * 0.6;
      const env: number = this.envelope(i, count, 0.02, 0.08);
      const val: number = Math.floor(s * env * 32767);
      v.setInt16(i * 2, val, true);
    }
    return buf;
  }

  private makeChord(freqs: number[], ms: number, vol: number): ArrayBuffer {
    const count: number = Math.floor(this.sampleRate * ms / 1000);
    const buf: ArrayBuffer = new ArrayBuffer(count * 2);
    const v: DataView = new DataView(buf);
    for (let i: number = 0; i < count; i++) {
      const t: number = i / this.sampleRate;
      let sum: number = 0;
      for (const f of freqs) {
        sum += Math.sin(2 * Math.PI * f * t);
      }
      const s: number = (sum / freqs.length) * vol * 0.4;
      const env: number = this.envelope(i, count, 0.06, 0.12);
      const val: number = Math.floor(s * env * 32767);
      v.setInt16(i * 2, val, true);
    }
    return buf;
  }

  private makeSequence(notes: Array<[number, number]>, vol: number): ArrayBuffer {
    let total: number = 0;
    const lens: number[] = [];
    for (const n of notes) {
      const s: number = Math.floor(this.sampleRate * n[1] / 1000);
      lens.push(s);
      total += s;
    }
    const buf: ArrayBuffer = new ArrayBuffer(total * 2);
    const v: DataView = new DataView(buf);
    let off: number = 0;
    for (let n: number = 0; n < notes.length; n++) {
      const freq: number = notes[n][0];
      const len: number = lens[n];
      for (let i: number = 0; i < len; i++) {
        const t: number = i / this.sampleRate;
        const s: number = Math.sin(2 * Math.PI * freq * t) * vol * 0.6;
        const env: number = this.envelope(i, len, 0.01, 0.06);
        const val: number = Math.floor(s * env * 32767);
        v.setInt16((off + i) * 2, val, true);
      }
      off += len;
    }
    return buf;
  }

  private envelope(i: number, total: number, attackRatio: number, releaseRatio: number): number {
    const attack: number = Math.floor(total * attackRatio);
    const release: number = Math.floor(total * releaseRatio);
    if (i < attack) {
      return i / Math.max(attack, 1);
    }
    if (i > total - release) {
      return (total - i) / Math.max(release, 1);
    }
    return 1;
  }

  release(): void {
    try {
      if (this.audioRenderer) {
        this.audioRenderer.stop((e: BusinessError) => {
          if (this.audioRenderer) {
            this.audioRenderer.release();
          }
        });
        this.audioRenderer = null;
      }
    } catch (e) {
      // ignore
    }
    this.ready = false;
  }
}

// ============ Background Music Player ============
class BgMusicPlayer {
  private avPlayer: media.AVPlayer | null = null;
  private ready: boolean = false;
  private settings: GameSettings;
  private baseVolume: number = 0.5;

  constructor(settings: GameSettings) {
    this.settings = settings;
  }

  async init(context: common.UIAbilityContext): Promise<void> {
    if (this.ready) {
      return;
    }

    try {
      const resMgr: resourceManager.ResourceManager = context.resourceManager;
      const fd: resourceManager.RawFileDescriptor = await resMgr.getRawFd('bgm.mp3');
      console.info('[BGM] Raw file opened, fd=' + fd.fd + ' length=' + fd.length);

      if (fd.length === 0) {
        console.error('[BGM] File is empty!');
        return;
      }

      const player: media.AVPlayer = await media.createAVPlayer();
      console.info('[BGM] AVPlayer created, state=idle');

      // Wait for initialized before calling prepare
      const initializedPromise: Promise<void> = new Promise<void>((resolve: Function, reject: Function) => {
        player.on('stateChange', (state: string) => {
          console.info('[BGM] state → ' + state);
          if (state === 'initialized') {
            resolve();
          } else if (state === 'error') {
            reject(new Error('Player error'));
          }
        });
        player.on('error', (err: BusinessError) => {
          console.error('[BGM] error: code=' + err.code + ' msg=' + err.message);
          reject(err);
        });
      });

      // Set source — triggers idle → initialized transition
      player.fdSrc = {
        fd: fd.fd,
        offset: fd.offset,
        length: fd.length
      };
      console.info('[BGM] fdSrc set, waiting for initialized...');

      await initializedPromise;
      console.info('[BGM] initialized, calling prepare()...');

      await player.prepare();
      console.info('[BGM] prepare() done');

      player.loop = true;
      console.info('[BGM] loop enabled');

      this.avPlayer = player;
      this.ready = true;
      this.applyVolume();

      if (this.settings.soundEnabled) {
        this.doPlay();
      }
    } catch (err) {
      this.ready = false;
      console.error('[BGM] Init failed: ' + JSON.stringify(err));
    }
  }

  isReady(): boolean {
    return this.ready && this.avPlayer !== null;
  }

  play(): void {
    if (!this.isReady()) {
      return;
    }
    if (!this.settings.soundEnabled) {
      return;
    }
    this.doPlay();
  }

  private doPlay(): void {
    if (!this.avPlayer) {
      return;
    }
    try {
      this.applyVolume();
      this.avPlayer.play();
      console.info('[BGM] Playing');
    } catch (err) {
      console.error('[BGM] Play error: ' + JSON.stringify(err));
    }
  }

  pause(): void {
    if (!this.isReady() || !this.avPlayer) {
      return;
    }
    try {
      this.avPlayer.pause();
    } catch (e) {
      // ignore
    }
  }

  setBaseVolume(vol: number): void {
    this.baseVolume = vol;
    this.applyVolume();
  }

  applyVolume(): void {
    if (!this.avPlayer) {
      return;
    }
    const vol: number = this.settings.soundEnabled ? this.baseVolume * this.settings.musicVolume : 0;
    try {
      this.avPlayer.setVolume(vol);
    } catch (e) {
      // ignore
    }
  }

  release(): void {
    try {
      if (this.avPlayer) {
        this.avPlayer.release();
        this.avPlayer = null;
      }
    } catch (e) {
      // ignore
    }
    this.ready = false;
  }
}

// ============ Sound Manager (facade) ============
export class SoundManager {
  private static instance: SoundManager;
  private settings: GameSettings = GameSettings.getInstance();
  private tone: ToneGenerator = new ToneGenerator();
  private bgMusic: BgMusicPlayer = new BgMusicPlayer(this.settings);
  private toneReady: boolean = false;
  private bgmReady: boolean = false;

  static getInstance(): SoundManager {
    if (!SoundManager.instance) {
      SoundManager.instance = new SoundManager();
    }
    return SoundManager.instance;
  }

  async initAudio(context: common.UIAbilityContext): Promise<void> {
    // Init tone and BGM independently — one failure won't block the other
    this.tone.init().then(() => {
      this.toneReady = true;
      console.info('[Sound] Tone effects ready');
    });

    this.bgMusic.init(context).then(() => {
      this.bgmReady = true;
      console.info('[Sound] BGM ready');
    });
  }

  refreshBgMusic(): void {
    if (!this.bgmReady) {
      return;
    }
    this.bgMusic.applyVolume();
    if (this.settings.soundEnabled) {
      this.bgMusic.play();
    } else {
      this.bgMusic.pause();
    }
  }

  setMusicVolume(vol: number): void {
    this.bgMusic.setBaseVolume(vol);
  }

  private triggerHaptic(type: HapticType): void {
    if (!this.settings.vibrationEnabled) {
      return;
    }
    try {
      let ms: number = 20;
      switch (type) {
        case HapticType.LIGHT:
          ms = 15;
          break;
        case HapticType.MEDIUM:
          ms = 30;
          break;
        case HapticType.HEAVY:
          ms = 50;
          break;
        case HapticType.SUCCESS:
          ms = 40;
          break;
        case HapticType.WARNING:
          ms = 60;
          break;
        case HapticType.ERROR:
          ms = 80;
          break;
      }
      vibrator.startVibration({ type: 'time', duration: ms }, { id: 0, usage: 'touch' });
    } catch (e) {
      // ignore
    }
  }

  private playSound(type: string): void {
    if (!this.settings.soundEnabled || !this.toneReady) {
      return;
    }

    switch (type) {
      case 'select':
        this.tone.playTone(880, 40, 0.25);
        break;
      case 'deselect':
        this.tone.playTone(660, 30, 0.2);
        break;
      case 'play':
        this.tone.playTone(520, 80, 0.3);
        break;
      case 'trickWin':
        this.tone.playSequence([[660, 80], [880, 120]], 0.3);
        break;
      case 'pass':
        this.tone.playSweep(400, 800, 150, 0.25);
        break;
      case 'heartsBroken':
        this.tone.playSweep(600, 200, 200, 0.3);
        break;
      case 'roundEnd':
        this.tone.playChord([523, 659, 784], 400, 0.3);
        break;
      case 'shootMoon':
        this.tone.playSequence([[660, 100], [880, 100], [1047, 100], [1320, 300]], 0.35);
        break;
      case 'gameEnd':
        this.tone.playSequence([[523, 150], [659, 150], [784, 150], [1047, 400]], 0.3);
        break;
      default:
        break;
    }
  }

  playCardSelect(): void {
    this.triggerHaptic(HapticType.LIGHT);
    this.playSound('select');
  }

  playCardDeselect(): void {
    this.triggerHaptic(HapticType.LIGHT);
    this.playSound('deselect');
  }

  playCardPlay(): void {
    this.triggerHaptic(HapticType.MEDIUM);
    this.playSound('play');
  }

  playTrickWin(): void {
    this.triggerHaptic(HapticType.HEAVY);
    this.playSound('trickWin');
  }

  playHeartsBroken(): void {
    this.triggerHaptic(HapticType.WARNING);
    this.playSound('heartsBroken');
  }

  playPassCards(): void {
    this.triggerHaptic(HapticType.MEDIUM);
    this.playSound('pass');
  }

  playRoundEnd(): void {
    this.triggerHaptic(HapticType.SUCCESS);
    this.playSound('roundEnd');
  }

  playGameEnd(): void {
    this.triggerHaptic(HapticType.HEAVY);
    this.playSound('gameEnd');
  }

  playShootTheMoon(): void {
    this.triggerHaptic(HapticType.HEAVY);
    this.playSound('shootMoon');
    setTimeout(() => this.triggerHaptic(HapticType.HEAVY), 200);
  }

  release(): void {
    this.tone.release();
    this.bgMusic.release();
    this.toneReady = false;
    this.bgmReady = false;
  }
}
