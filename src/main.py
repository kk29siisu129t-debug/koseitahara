import argparse
from generate_content import generate_tweet, generate_note_draft
from post_to_x import post_tweet

def run_x_automation():
    print("Generating tweet...")
    tweet_text = generate_tweet()
    print(f"Generated text:\n{tweet_text}\n")
    
    print("Posting to X...")
    post_tweet(tweet_text)

def run_note_automation():
    print("Generating Note draft...")
    note_content = generate_note_draft()
    print("Generated Note Article Draft:")
    print("=" * 40)
    print(note_content)
    print("=" * 40)
    
    # 今は【A案（半自動）】を想定し、ファイルに書き出すかクラウドストレージAPIに渡す形にします。
    with open("note_draft.md", "w", encoding="utf-8") as f:
        f.write(note_content)
    print("Saved draft to note_draft.md. Please copy and paste this to note.com.")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Automate X and Note posting.")
    parser.add_argument("--task", choices=["x", "note"], required=True, help="Task to run: 'x' for Twitter, 'note' for Note.")
    
    args = parser.parse_args()
    
    if args.task == "x":
        run_x_automation()
    elif args.task == "note":
        run_note_automation()
