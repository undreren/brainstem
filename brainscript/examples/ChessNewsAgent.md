# ChessNewsAgent

Multi-agent lichess blog scanner with inner `PostSummarizer` frames. Maps to `chess-news-agent.sh` from the bash harness spike.

**Exercises:** `with Agent`, `choose` / `refuse` / `escalate`, `for each`, var spill (`Curl`), `read var as html`, frame policies (`outer_only` / `inner_only`).

```bs
// ChessNewsAgent.bs
// BrainScript v0 draft — maps to chess-news-agent.sh

config {
    name: "chess-news-agent"
    log: "chess-news-agent.log"
    output: "chess_news.md"
    max_turns: 50
}

// --- tools ----------------------------------------------------------------

tool Curl {
    description: "Fetch http(s) URL body as text. Large responses spill to a Var."
    parameters:
        url:
            type: string
            description: "http or https URL"
    result:
        type: Var | string
    spill: auto
    script: bash """
        curl -sfL --max-time 30 \
          -H 'User-Agent: chess-news-agent/1.0' \
          --max-filesize 5242880 \
          '$url'
    """
}

tool Grep {
    description: "Search a spilled Var with extended regex. Returns URL strings."
    parameters:
        pattern:
            type: string
        source:
            type: Var
            description: "Var name to search (not $source)"
        unique:
            type: bool
            default: true
        max_matches:
            type: int
            default: 200
    result:
        type: { matches: [string], count: int }
    script: harness "grep"   // compiles to existing plugin for v0
}

tool InitOutput {
    description: "Create or overwrite the agent output file with initial markdown."
    parameters:
        text:
            type: string
    result:
        type: { ok: bool, file: string, bytes: int }
    frames: outer_only
    script: harness "init_output"
}

tool AppendOutput {
    description: "Append one markdown section to the output file."
    parameters:
        text:
            type: string
    result:
        type: { ok: bool, file: string, bytes: int }
    frames: inner_only
    script: harness "append_output"
}

tool GetLocalTime {
    description: "Current local datetime as ISO string"
    parameters: {}
    result:
        type: string
    script: python3 """
from datetime import datetime
print(datetime.now().astimezone().isoformat(timespec='seconds'))
"""
}

// --- agents ---------------------------------------------------------------

agent PostSummarizer {
    model: gemma4:e4b-mlx
    system: """
        You summarize a single Lichess blog post.
        Read the HTML var, extract title and 2–4 sentence summary.
        Output markdown only: ## title, URL line, summary paragraphs.
        Never assemble the full document — one section per task.
    """
    tools: [ Curl, AppendOutput ]
    agents: none
    skills: [ summarize_post ]
    max_inner_turns: 10
}

agent ChessNewsAgent {
    model: gemma4:12b-mlx
    system: "Orchestrate lichess blog scanning. Delegate per-post work to PostSummarizer."
    tools: [ Curl, Grep, InitOutput ]
    agents: [ PostSummarizer ]
    skills: [ scan_lichess_blog ]
    vars {
        blog_grep_pattern: 'href="/@/[^"]+/blog/[^"]+"'
    }
}

// --- skills ---------------------------------------------------------------

skill summarize_post(postUrl: string) -> string
    with PostSummarizer worker {
        let page = call Curl(url: postUrl)
        read page as html

        choose "Can you extract a title and faithful summary from this post?" {
            choice "Yes": {
                let section = format """
## {title}

{postUrl}

{summary}
"""
                call AppendOutput(text: section)
                return "ok"
            }
            choice "Unreadable": {
                let fallback = format """
## (could not parse)

{postUrl}

Summary unavailable — page structure not recognized.
"""
                call AppendOutput(text: fallback)
                return "skipped"
            }
            refuse: escalate prompt(worker, "Post HTML is confusing or paywalled: {postUrl}")
        }
    }

skill scan_lichess_blog() -> string {
    let homepage = call Curl(url: "https://lichess.org")
    let found = call Grep(
        pattern: $blog_grep_pattern,
        source: homepage
    )

    let postUrls = filter found.matches where url =>
        not url.ends_with("/blog/") and url.contains("/blog/")

    when postUrls.is_empty() {
        return "No blog posts found on lichess.org front page."
    }

    let today = call GetLocalTime() |> format_date("YYYY-MM-DD")
    call InitOutput(text: "# Lichess blog summaries\n\n{today}\n")

    let results = for each url in postUrls
        with PostSummarizer worker {
            run summarize_post(url)
        }

    return "Wrote chess_news.md ({results.count} posts)"
}

// --- entrypoint -----------------------------------------------------------

run ChessNewsAgent {
    prompt: "Scan lichess.org for blog posts on the front page, read each post, and summarize them into chess_news.md."
    skill: scan_lichess_blog
    respond: result
}
```
