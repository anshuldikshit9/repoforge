# CodePilot | AI Coding Workspace

CodePilot indexes a selected codebase, retrieves relevant source context, and uses an LLM to propose file edits. The web workspace displays each change as a diff and requires an explicit accept or reject decision before an approved file is saved or downloaded.

**Web app:** [Open CodePilot](https://codepilot-anshul.onrender.com) · **Source:** [GitHub repository](https://github.com/anshuldikshit9/codepilot-assistant)

## Resume-aligned overview

- **Source retrieval:** BM25 ranking with Python AST-aware chunks and line-based fallback chunks to find relevant code for a request.
- **AI integration:** FastAPI sends the selected context to the configured Groq chat API and structures proposed file changes for review.
- **Review-first editing:** JavaScript UI renders per-file diffs with accept/reject controls; local saving checks the file against its loaded snapshot before writing.
- **Persistence:** SQLite stores conversation history; uploaded source and pending proposals are session data.

## Web workflow

1. Open a sample workspace, upload supported source files, or connect a local folder in a supported desktop Chromium browser.
2. Ask a focused question or request a code change.
3. Inspect source-grounded responses and the proposed diff for each file.
4. Accept or reject each proposal. For local handles, save an accepted file through the browser's write permission flow; for uploads, download the accepted result.

The hosted app does not execute repository code, run generated shell commands, or push commits. Folder and file access are provided by browser file APIs. Writes happen one file at a time, so a multi-file change is not an atomic transaction. Local editing mode is restricted to loopback and is disabled in the hosted deployment.

## Architecture

Browser UI (JavaScript) → FastAPI routes → BM25 retrieval / AST chunking → Groq chat API
                           ↓
                     SQLite history
                           ↓
             structured file proposal → diff review → user-approved save/export

The browser demo uses lexical BM25 retrieval and bounded in-memory workspace copies. The repository also contains a local agent/CLI path with Chroma retrieval and optional Qdrant modules; those components have separate configuration and should not be inferred to be active in the hosted demo.

## Technology

| Area | Implementation |
|---|---|
| API | Python, FastAPI, Pydantic |
| Browser UI | JavaScript, HTML, CSS |
| Retrieval | BM25, Python AST chunks, line chunks |
| Model access | Groq OpenAI-compatible chat API |
| Persistence | SQLite conversation history |
| Delivery | Render web service, Docker configuration |

## Run the web app locally

From the repository root, create and activate a Python virtual environment, then install the web requirements:

```powershell
py -m venv .venv
.venv/Scripts/python.exe -m pip install -r requirements-web.txt
```

Copy .env.example to .env if needed. Set GROQ_API_KEY to enable model responses; without a key, the app provides labelled source-search results. Start the server:

```powershell
.venv/Scripts/python.exe -m uvicorn educosys_claude.web.app:app --host 127.0.0.1 --port 8765
```

Open http://127.0.0.1:8765. Keep credentials in local environment settings and out of Git.

## Tests and evaluation

Install development dependencies and run the project checks:

```powershell
.venv/Scripts/python.exe -m pip install -r requirements-dev.txt
.venv/Scripts/python.exe -m pytest tests -q
node --test tests/browser.test.cjs
.venv/Scripts/python.exe scripts/evaluate_retrieval.py
```

The retrieval script reports file-level Hit@1 over a small, authored sample set; it is not a general answer-accuracy or hallucination benchmark.

## Constraints

- The web workspace accepts up to 150 supported UTF-8 text files, 120 KB per file and 1 MB total. Binary files and many configuration/hidden files are excluded.
- A proposal can change at most eight files; relevant source outside the selected context cannot be edited.
- Session workspace copies and proposals can be lost on server restart or expiry. Download accepted uploaded-workspace changes before leaving.
- Generated code can be wrong. Review every diff and run the project's own checks after applying changes.
- The browser demo is separate from the local CLI integrations. Shell and MCP tools are disabled by default in local mode and should only be enabled for a trusted local workspace.
