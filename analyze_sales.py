import os
import glob
import numpy as np
import librosa
import matplotlib.pyplot as plt
import whisper

def analyze_video(file_path):
    print(f"[{file_path}] の解析を開始します...")
    
    # モデルのロード(CPUでも動くようにbaseを使用)
    print("AIモデル(Whisper)を読み込んでいます...")
    model = whisper.load_model("base")
    
    # --- 文字起こし ---
    print("文字起こしを実行中... (これには動画の長さと同じくらい時間がかかる場合があります)")
    result = model.transcribe(file_path, language="ja")
    
    # --- 音量(盛り上がり)解析 ---
    print("音量（盛り上がり）を解析中...")
    # サンプリングレート16000Hzで読み込み
    y, sr = librosa.load(file_path, sr=16000)
    
    # 10秒ごとのウィンドウでRMS（エネルギー）を計算
    hop_length = sr * 10
    rms = librosa.feature.rms(y=y, frame_length=hop_length, hop_length=hop_length)[0]
    
    # 時間軸の生成
    times = librosa.frames_to_time(np.arange(len(rms)), sr=sr, hop_length=hop_length)
    
    # グラフの作成
    plt.figure(figsize=(10, 4))
    plt.plot(times, rms, label="Voice Volume (Energy)", color="orange")
    plt.fill_between(times, 0, rms, alpha=0.3, color="orange")
    plt.title("Sales Call Engagement (Volume over time)")
    plt.xlabel("Time (seconds)")
    plt.ylabel("Volume (RMS)")
    plt.grid(True)
    
    # 画像として保存
    base_name = os.path.splitext(file_path)[0]
    img_path = f"{base_name}_volume_graph.png"
    plt.savefig(img_path)
    plt.close()
    
    # 結果テキスト作成
    out_text_path = f"{base_name}_analysis.txt"
    with open(out_text_path, "w", encoding="utf-8") as f:
        f.write(f"=== 営業録画解析結果: {os.path.basename(file_path)} ===\n\n")
        f.write("【音量(盛り上がり)のピーク】\n")
        # 上位5つの盛り上がりポイントを特定
        top_indices = np.argsort(rms)[-5:][::-1]
        for idx in top_indices:
            f.write(f" - {int(times[idx])}秒付近: 音量レベル {rms[idx]:.3f}\n")
        
        f.write("\n【文字起こし結果】\n")
        for segment in result["segments"]:
            start = int(segment["start"])
            end = int(segment["end"])
            text = segment["text"]
            f.write(f"[{start}s - {end}s] {text}\n")

    print(f"解析完了！\nグラフ: {img_path}\n文字起こし: {out_text_path}")


def main():
    print("自動解析ツールを起動しました。")
    # カレントディレクトリの動画・音声ファイルを検索
    files = glob.glob("*.mp4") + glob.glob("*.m4a") + glob.glob("*.wav") + glob.glob("*.mov")
    
    if not files:
        print("エラー: 現在のフォルダに動画・音声ファイル（mp4, m4a, mov等）が見つかりません。")
        print("Google Driveから対象の動画をこのフォルダにダウンロードしてから再度実行してください。")
        return
        
    for file in files:
        analyze_video(file)

if __name__ == "__main__":
    main()
