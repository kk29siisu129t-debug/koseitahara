import os
import tweepy

def get_twitter_client():
    """X APIの認証を行い、クライアントを返す"""
    api_key = os.environ.get("X_API_KEY")
    api_secret = os.environ.get("X_API_SECRET")
    access_token = os.environ.get("X_ACCESS_TOKEN")
    access_token_secret = os.environ.get("X_ACCESS_TOKEN_SECRET")

    if not all([api_key, api_secret, access_token, access_token_secret]):
        raise ValueError("X API credentials are not fully set in environment variables.")

    client = tweepy.Client(
        consumer_key=api_key,
        consumer_secret=api_secret,
        access_token=access_token,
        access_token_secret=access_token_secret
    )
    return client

def post_tweet(text):
    """Xにツイートを投稿する"""
    client = get_twitter_client()
    try:
        response = client.create_tweet(text=text)
        print(f"Successfully posted tweet: {response.data}")
        return True
    except Exception as e:
        print(f"Error posting tweet: {e}")
        return False
