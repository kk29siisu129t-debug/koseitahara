@echo off
chcp 65001 > nul
echo ========================================================
echo POTEX 営業録画解析ツール （文字起こし＆盛り上がり解析）
echo ========================================================
echo.

echo 【初回セットアップ】必要なAIライブラリをインストールしています...
echo ※数分〜十数分かかる場合がありますが、そのままお待ちください。
python -m pip install --upgrade pip
pip install setuptools wheel
pip install openai-whisper librosa matplotlib soundfile

echo.
echo ========================================================
echo 【解析スタート】動画ファイルの解析を開始します...
echo ※動画1時間あたり、数十分程度の時間がかかります。
echo ========================================================
python analyze_sales.py

echo.
echo 全ての処理が完了しました！
echo 出力された「[ファイル名]_analysis.txt」と「[ファイル名]_volume_graph.png」を
echo チャット画面にアップロード（またはドラッグ＆ドロップ）してください。
echo.
pause
