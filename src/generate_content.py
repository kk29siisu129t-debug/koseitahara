import os
import requests
import json

def generate_tweet(theme="ビジネスの自動化と効率化"):
    """X用のツイート文章を生成する"""
    api_key = os.environ.get("GEMINI_API_KEY")
    if not api_key:
        raise ValueError("GEMINI_API_KEY is not set.")
        
    prompt = f"""
あなたは、独立して自身の会社を経営している若手経営者です。
以下のペルソナとスタイルを厳密に守り、Twitter（X）で反響を呼びやすい、140字以内の投稿文を作成してください。

【ペルソナとトーン＆マナー】
・情熱的で成長意欲が高く、プロフェッショナルな視点を持つ（熱量やリーダーシップを感じさせる）。
・同時に、読者に寄り添う優しさや共感性があり、メンターのように語りかける（「みんな大丈夫だぜ」というような安心感）。
・絵文字は最小限（使うとしても1つ程度）。
・重要なキーワードには「」を使って強調する。
・【重要】現在独立して会社を経営していますが、**採用活動や前職（過去の特定の職歴）に関する内容は一切含めない**でください。

テーマ: {theme}
ハッシュタグは2つまで含めてください。
"""
    
    url = f"https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key={api_key}"
    payload = {
        "contents": [{"parts": [{"text": f"You are a professional business marketer.\n{prompt}"}]}],
        "generationConfig": {
            "temperature": 0.7,
            "maxOutputTokens": 150
        }
    }
    
    response = requests.post(url, headers={"Content-Type": "application/json"}, json=payload)
    if response.status_code != 200:
        raise Exception(f"Gemini API Error: {response.text}")
        
    data = response.json()
    return data['candidates'][0]['content']['parts'][0]['text'].strip()

def generate_note_draft(theme="ビジネスの自動化と効率化"):
    """Note用の記事構成案と本文を生成する"""
    api_key = os.environ.get("GEMINI_API_KEY")
    if not api_key:
        raise ValueError("GEMINI_API_KEY is not set.")
        
    prompt = f"""
あなたは、独立して自身の会社を経営している若手経営者です。
以下のペルソナとスタイルを厳密に守り、Noteで読者が「保存しておきたい」と思えるような、深い考察を含む構成のしっかりしたブログ記事を作成してください。

【ペルソナとトーン＆マナー】
・情熱的で成長意欲が高く、プロフェッショナルな視点を持つリーダー。
・同時に、読者に寄り添う優しさや共感性があり、親身なメンターのように語りかける会話調の文章。
・絵文字は最小限。
・重要なフレーズには「」を使って強調する。
・【重要】現在独立して会社を経営していますが、**採用活動や前職（過去の特定の職歴）に関する内容は一切含めない**でください。

マークダウン形式で見出しを付け、2000文字程度で出力してください。
テーマ: {theme}
"""
    
    url = f"https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-pro:generateContent?key={api_key}"
    payload = {
        "contents": [{"parts": [{"text": f"You are a professional business writer.\n{prompt}"}]}],
        "generationConfig": {
            "temperature": 0.7,
            "maxOutputTokens": 3000
        }
    }
    
    response = requests.post(url, headers={"Content-Type": "application/json"}, json=payload)
    if response.status_code != 200:
        raise Exception(f"Gemini API Error: {response.text}")
        
    data = response.json()
    return data['candidates'][0]['content']['parts'][0]['text'].strip()
