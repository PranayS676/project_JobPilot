# ============================================================
# JobPilot — GitHub Labels, Milestones & Issues Creator
# Run this from PowerShell: .\create_github_issues.ps1
# Requires: gh auth login (already done)
# ============================================================

$REPO = "PranayS676/project_JobPilot"

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host " JobPilot GitHub Setup Script" -ForegroundColor Cyan
Write-Host " Repo: $REPO" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

# -------------------------------------------------------
# STEP 1: LABELS
# -------------------------------------------------------
Write-Host "`n[1/3] Creating labels..." -ForegroundColor Yellow

$labels = @(
    @{name="frontend";      color="0075ca"; desc="User interface and React components"},
    @{name="backend";       color="e4e669"; desc="FastAPI services and APIs"},
    @{name="ai";            color="9b59b6"; desc="OpenAI integration and AI services"},
    @{name="infra";         color="f39c12"; desc="Docker, environment, infrastructure"},
    @{name="connector";     color="1abc9c"; desc="Job source connectors"},
    @{name="database";      color="e74c3c"; desc="PostgreSQL schema and migrations"},
    @{name="auth";          color="2ecc71"; desc="Authentication and authorization"},
    @{name="testing";       color="95a5a6"; desc="Tests and QA"},
    @{name="devops";        color="34495e"; desc="CI/CD pipelines and automation"},
    @{name="documentation"; color="bdc3c7"; desc="Docs, guides, READMEs"},
    @{name="P0-critical";   color="d73a4a"; desc="Must be done - blocks all downstream work"},
    @{name="P1-high";       color="e99b29"; desc="Important for MVP"},
    @{name="P2-medium";     color="0075ca"; desc="Nice to have for MVP"},
    @{name="P3-low";        color="cfd3d7"; desc="Post-MVP / optional"},
    @{name="good-first-issue"; color="7057ff"; desc="Good for new contributors"},
    @{name="blocked";       color="d93f0b"; desc="Waiting on another issue"},
    @{name="needs-design";  color="fef2c0"; desc="Requires UX/design decisions first"}
)

foreach ($label in $labels) {
    gh label create $label.name --repo $REPO --color $label.color --description $label.desc --force 2>&1 | Out-Null
    Write-Host "  ✓ Label: $($label.name)" -ForegroundColor Green
}

Write-Host "Labels created." -ForegroundColor Green

# -------------------------------------------------------
# STEP 2: MILESTONES
# -------------------------------------------------------
Write-Host "`n[2/3] Creating milestones..." -ForegroundColor Yellow

$milestones = @(
    @{title="Phase 0 — Infrastructure Setup";     desc="Week 1: Docker, DB schema, Auth, CI/CD"},
    @{title="Phase 1 — Unified Job Feed";         desc="Weeks 2-3: Connectors, deduplication, job dashboard"},
    @{title="Phase 2 — Resume Profile & Scoring"; desc="Weeks 4-5: Resume upload, AI parsing, match scoring"},
    @{title="Phase 3 — AI Tailored Resume";       desc="Weeks 6-8: Resume tailoring, cover letters, PDF export"},
    @{title="Phase 4 — Assisted Apply & Tracker"; desc="Weeks 9-10: Application tracker, Apply Pack, insights"},
    @{title="Phase 5 — Advanced Connectors";      desc="Post-MVP: Gmail, embeddings, browser extension"}
)

foreach ($ms in $milestones) {
    gh api repos/$REPO/milestones --method POST -f title=$ms.title -f description=$ms.desc 2>&1 | Out-Null
    Write-Host "  ✓ Milestone: $($ms.title)" -ForegroundColor Green
}

Write-Host "Milestones created." -ForegroundColor Green

# -------------------------------------------------------
# STEP 3: ISSUES
# -------------------------------------------------------
Write-Host "`n[3/3] Creating 44 issues..." -ForegroundColor Yellow

function New-Issue {
    param($title, $labels, $milestone, $body)
    gh issue create --repo $REPO --title $title --label $labels --milestone $milestone --body $body 2>&1 | Out-Null
    Write-Host "  ✓ $title" -ForegroundColor Green
}

# ==================== PHASE 0 ====================
$m0 = "Phase 0 — Infrastructure Setup"

New-Issue "[INFRA] Initialize repository folder structure and base configuration" `
    "infra,devops,P0-critical,good-first-issue" $m0 `
    "## Summary
Create the full folder scaffold as defined in the architecture.

## Folder Structure
- /frontend   — React application
- /backend    — FastAPI services
- /connectors — Job ingestion modules
- /workers    — Background tasks
- /infra      — Docker & environment configs

## Tasks
- Create all directories with .gitkeep placeholder files
- Add root .gitignore (Python, Node, Docker, IDE artifacts)
- Add .env.example with all required env var keys
- Add root Makefile with targets: up, down, migrate, test

## Acceptance Criteria
- [ ] All directories created and committed
- [ ] .gitignore covers Python, Node, Docker, IDE artifacts
- [ ] .env.example has all required env var placeholders
- [ ] Makefile has up, down, migrate, test targets

**Depends on:** Nothing — this is the first issue"

New-Issue "[INFRA] Set up Docker Compose for local development environment" `
    "infra,devops,P0-critical" $m0 `
    "## Summary
Create docker-compose.yml for the full local dev environment.

## Services
- postgres (PostgreSQL 15) — port 5432
- redis (Redis 7) — port 6379
- backend (FastAPI with hot reload) — port 8000
- frontend (React dev server) — port 3000
- worker (Celery worker)

## Acceptance Criteria
- [ ] docker compose up starts all services
- [ ] Backend accessible at localhost:8000
- [ ] Frontend accessible at localhost:3000
- [ ] Postgres and Redis data persist across restarts
- [ ] All services communicate with each other

**Depends on:** #1"

New-Issue "[DATABASE] Design and implement PostgreSQL schema with Alembic migrations" `
    "database,backend,P0-critical" $m0 `
    "## Summary
Set up Alembic and create the initial database migration with all core tables.

## Tables
- users: id, email, name, hashed_password, preferences, created_at
- sources: id, user_id, type, config (JSON), last_fetched_at
- jobs: id, source_id, title, company, location, description, apply_url, fingerprint_hash, fetched_at
- resumes: id, user_id, raw_text, structured_data (JSON), created_at
- resume_versions: id, resume_id, job_id, tailored_content (JSON), created_at
- applications: id, user_id, job_id, resume_version_id, status (ENUM), notes, follow_up_date, created_at

## Status ENUM
saved -> applied -> interview -> offer -> rejected

## Acceptance Criteria
- [ ] alembic upgrade head runs without errors
- [ ] All tables created with correct columns and types
- [ ] Foreign key relationships enforced
- [ ] Indexes on user_id, fingerprint_hash, status
- [ ] alembic downgrade works cleanly

**Depends on:** #2"

New-Issue "[AUTH] Implement JWT authentication backend (register, login, token refresh)" `
    "backend,auth,P0-critical" $m0 `
    "## Summary
Implement complete JWT-based authentication in FastAPI.

## Endpoints
- POST /auth/register — create account
- POST /auth/login — return JWT access + refresh tokens
- POST /auth/refresh — exchange refresh token
- GET /auth/me — current user info (protected)
- POST /auth/logout — invalidate refresh token

## Technical Details
- Password hashing: passlib[bcrypt]
- JWT library: python-jose
- Access token TTL: 15 minutes
- Refresh token TTL: 7 days

## Acceptance Criteria
- [ ] Register creates user with hashed password
- [ ] Login returns valid access + refresh tokens
- [ ] Protected routes return 401 without valid token
- [ ] Token expiry enforced
- [ ] Unit tests for all auth endpoints

**Depends on:** #3"

New-Issue "[FRONTEND] Implement authentication UI (login, register, protected routes)" `
    "frontend,auth,P0-critical,needs-design" $m0 `
    "## Summary
Build the authentication pages and session management in React + TypeScript.

## Components
- pages/LoginPage.tsx — email + password form
- pages/RegisterPage.tsx — name + email + password
- context/AuthContext.tsx — auth state, token storage
- api/auth.ts — API client functions
- components/ProtectedRoute.tsx — redirect unauthenticated users

## Acceptance Criteria
- [ ] User can register and is redirected to dashboard
- [ ] User can login and session persists on page refresh
- [ ] Invalid credentials shows clear error message
- [ ] Unauthenticated users redirected to /login
- [ ] Logout clears tokens and redirects to /login

**Depends on:** #4"

New-Issue "[DEVOPS] Set up GitHub Actions CI pipeline (lint, test, build)" `
    "devops,testing,P1-high" $m0 `
    "## Summary
Set up automated CI to run on all PRs and pushes to main.

## Checks
### Backend
- ruff linting and formatting
- mypy type checking
- pytest unit + integration tests
- Coverage report (fail if <70%)

### Frontend
- eslint linting
- tsc --noEmit type checking
- vitest unit tests

## Acceptance Criteria
- [ ] CI runs automatically on all PRs
- [ ] Failing tests block merge
- [ ] Lint errors block merge
- [ ] CI completes in under 5 minutes

**Depends on:** #1"

New-Issue "[DOCS] Write developer setup guide and contribution guidelines" `
    "documentation,P2-medium,good-first-issue" $m0 `
    "## Summary
Create comprehensive developer documentation so any new contributor can get started.

## Files
### CONTRIBUTING.md
- Prerequisites (Docker, Node 20, Python 3.11)
- Step-by-step local setup
- How to run tests
- Branch naming conventions
- PR process

### Update README.md
- Quick Start section
- Architecture diagram
- Tech stack badges

## Acceptance Criteria
- [ ] New developer can run the project from scratch using the guide
- [ ] All commands are copy-pasteable and tested

**Depends on:** #2"

# ==================== PHASE 1 ====================
$m1 = "Phase 1 — Unified Job Feed"

New-Issue "[CONNECTOR] Build base connector interface and plugin framework" `
    "backend,connector,P0-critical" $m1 `
    "## Summary
Create the abstract base class and shared data models that all job connectors will implement.

## Base Class Interface
abstract class BaseConnector:
  - search_jobs(query, filters) -> List[JobData]
  - get_job_details(job_id) -> JobData
  - get_apply_link(job_id) -> str

## JobData Model (Pydantic)
- title, company, location, description, apply_url
- source_type, external_id, posted_at, salary_range, job_type

## Acceptance Criteria
- [ ] Base class is importable and ABC enforced
- [ ] JobData model validates all required fields
- [ ] Connector registry can register and retrieve connectors by name
- [ ] Unit tests for registry and model validation

**Depends on:** #3"

New-Issue "[CONNECTOR] Implement RSS feed job connector" `
    "backend,connector,P1-high" $m1 `
    "## Summary
Build a connector that fetches and parses RSS/Atom job feeds.

## Features
- Parse standard RSS 2.0 and Atom feeds using feedparser
- Configurable field mappings (title, company, description, apply link)
- Rate limiting (max 1 request per 10 seconds per source)
- Timeout handling (10s per request)

## Acceptance Criteria
- [ ] Successfully fetches and parses standard RSS job feeds
- [ ] Returns list of normalized JobData objects
- [ ] Handles malformed feeds gracefully
- [ ] Rate limiting enforced
- [ ] Unit tests with mock feedparser responses

**Depends on:** #8"

New-Issue "[CONNECTOR] Implement CSV upload job connector" `
    "backend,connector,P1-high" $m1 `
    "## Summary
Build a connector that parses CSV files uploaded by users containing job listings.

## Endpoint
POST /sources/csv/upload — multipart file upload

## Features
- Accept CSV/TSV files (auto-detect delimiter)
- Configurable column mapping
- Validate required fields: title, company, apply_url
- Max file size: 10MB
- Return: {success: N, failed: M, errors: [...]}

## Acceptance Criteria
- [ ] CSV with standard columns ingests successfully
- [ ] Invalid rows skipped with error logged
- [ ] Max file size enforced (10MB)
- [ ] Returns success/failure counts
- [ ] Tests with valid, invalid, and edge-case CSV files

**Depends on:** #8"

New-Issue "[CONNECTOR] Implement career site connector (Greenhouse and Lever patterns)" `
    "backend,connector,P1-high" $m1 `
    "## Summary
Build a connector for company career pages using public APIs.

## Supported Patterns
- Greenhouse: boards-api.greenhouse.io/v1/boards/{company}/jobs
- Lever: api.lever.co/v0/postings/{company}
- Generic: configurable CSS selector scraper

## ToS Compliance
- Use only publicly accessible endpoints
- No credential-based access
- Respect rate limits

## Acceptance Criteria
- [ ] Greenhouse connector fetches jobs correctly
- [ ] Lever connector fetches jobs correctly
- [ ] Generic scraper works with configurable selectors
- [ ] robots.txt respected for generic scraper
- [ ] Integration tests using VCR cassettes

**Depends on:** #8"

New-Issue "[BACKEND] Implement job deduplication engine using fingerprint hashing" `
    "backend,database,P1-high" $m1 `
    "## Summary
Prevent duplicate jobs from being stored when same job appears from multiple sources.

## Algorithm
1. Normalize: lowercase title + company + location
2. Generate: fingerprint_hash = SHA256(normalized fields)
3. Before insert: check if hash exists in DB
4. If duplicate: skip, update last_seen_at
5. If new: insert job record

## Acceptance Criteria
- [ ] Exact duplicate jobs stored only once
- [ ] Hash computed consistently (case-insensitive)
- [ ] last_seen_at updated when duplicate encountered
- [ ] Unit tests: exact duplicates, near-duplicates, unique jobs

**Depends on:** #8, #3"

New-Issue "[BACKEND] Implement job normalization service" `
    "backend,P1-high" $m1 `
    "## Summary
Normalize raw job data from connectors into a consistent format before storage.

## Normalizations
- Location: extract city/state, detect Remote
- Job type: detect full-time/part-time/contract/remote
- Description: strip HTML, remove excessive whitespace, truncate to 5000 chars
- Salary: extract salary range using regex
- Title: remove company name if appended

## Acceptance Criteria
- [ ] All JobData objects pass through normalizer before DB insert
- [ ] Location has consistent format
- [ ] Description is plain text (no HTML)
- [ ] Unit tests for each normalization type

**Depends on:** #8"

New-Issue "[BACKEND] Implement job feed API endpoints (list, filter, search, paginate)" `
    "backend,P1-high" $m1 `
    "## Summary
Build REST API endpoints for the job feed.

## Endpoints
- GET /jobs — paginated list with filters
- GET /jobs/{id} — single job detail
- GET /jobs/search?q= — full-text search
- POST /jobs/{id}/save — bookmark a job
- DELETE /jobs/{id}/save — remove bookmark
- GET /jobs/saved — list bookmarked jobs

## Filter Parameters
location, remote, company, title, source, days_ago, sort, cursor, limit

## Acceptance Criteria
- [ ] All endpoints require authentication
- [ ] Paginated results with next_cursor
- [ ] Combined filters work correctly
- [ ] Response time < 200ms
- [ ] OpenAPI docs auto-generated via FastAPI

**Depends on:** #12, #13, #4"

New-Issue "[FRONTEND] Build unified job dashboard with filters and search" `
    "frontend,P1-high,needs-design" $m1 `
    "## Summary
Build the main job feed page — the primary UI users see after login.

## Components
- JobCard: title, company, location, match score badge, save button
- FilterSidebar: location, job type, date range, company
- SearchBar: debounced (300ms), keyboard shortcut Ctrl+K
- JobFeed: infinite scroll / Load more pagination
- Loading skeleton states

## Acceptance Criteria
- [ ] Jobs load from API and render correctly
- [ ] All filter combinations work
- [ ] Search with 300ms debounce
- [ ] Bookmark toggle works and persists
- [ ] URL reflects active filters
- [ ] Responsive on mobile (320px+)

**Depends on:** #14, #5"

New-Issue "[BACKEND] Set up Celery background workers for connector polling" `
    "backend,devops,P2-medium" $m1 `
    "## Summary
Run connectors automatically in the background every 30 minutes.

## Tasks
- poll_all_sources: runs every 30 min via Celery Beat
- poll_single_source: on-demand when user adds new source
- Results piped through normalizer and deduplication

## Acceptance Criteria
- [ ] Workers start with: celery -A workers worker --beat
- [ ] Sources polled every 30 minutes
- [ ] Worker errors logged, do not crash process
- [ ] Failed tasks retried up to 3 times with exponential backoff

**Depends on:** #9, #11, #2"

New-Issue "[TESTING] Integration tests for all connectors and deduplication" `
    "testing,P2-medium" $m1 `
    "## Summary
Write comprehensive tests for connector implementations and deduplication engine.

## Test Coverage
- RSS connector: valid feeds, malformed feeds, timeouts
- CSV connector: valid/invalid/edge-case files
- Career site connector: Greenhouse, Lever with VCR cassettes
- Deduplication: exact duplicates, near-duplicates, unique jobs
- Normalizer: each normalization type

## Acceptance Criteria
- [ ] >80% code coverage for connector and service layer
- [ ] No real network calls in tests (mocked/VCR)
- [ ] All tests pass in CI in < 30 seconds

**Depends on:** #9, #10, #11, #12, #13"

# ==================== PHASE 2 ====================
$m2 = "Phase 2 — Resume Profile & Scoring"

New-Issue "[BACKEND] Resume upload API with file parsing and structured storage" `
    "backend,P0-critical" $m2 `
    "## Summary
Build the API for users to upload their resume files (PDF or DOCX).

## Endpoints
- POST /resumes/upload — upload PDF or DOCX file
- GET /resumes — list user's resumes
- GET /resumes/{id} — get resume detail
- DELETE /resumes/{id} — delete resume
- PATCH /resumes/{id}/activate — set as active resume

## Technical Details
- PDF parsing: pypdf2
- DOCX parsing: python-docx
- Validate MIME type (not just extension)
- Max file size: 5MB

## Acceptance Criteria
- [ ] PDF and DOCX files upload and text extracted
- [ ] Wrong file type returns 422
- [ ] File over 5MB returns 413
- [ ] Active resume returned in GET /resumes/active
- [ ] Unit tests for file parsing edge cases

**Depends on:** #4, #3"

New-Issue "[AI] Implement OpenAI resume parser to extract structured data" `
    "backend,ai,P0-critical" $m2 `
    "## Summary
Use OpenAI GPT-4o to parse raw resume text into structured data.

## Output: StructuredResume Model
- contact: ContactInfo
- summary: Optional[str]
- work_experience: List[WorkExperience] (company, title, dates, bullets)
- education: List[Education]
- skills: List[str]
- certifications: List[str]

## No-Fabrication Policy
Only extract what is explicitly in the resume — never invent content.

## Acceptance Criteria
- [ ] Correctly parses all major sections from 5 diverse resumes
- [ ] Returns valid StructuredResume Pydantic model
- [ ] Handles unusual resume formats gracefully
- [ ] No hallucinated content
- [ ] Unit tests with mocked OpenAI responses

**Depends on:** #18"

New-Issue "[AI] Implement job-resume match scoring engine (0-100 score)" `
    "backend,ai,P1-high" $m2 `
    "## Summary
Compare user's structured resume against a job description to generate a relevance score.

## API
- POST /jobs/{job_id}/score — trigger scoring
- GET /jobs/{job_id}/score — get score result (200 ready, 202 processing)
- Score cached in Redis: key match:{resume_id}:{job_id}, TTL 24h

## Output
- score: 0-100
- matched_skills: list
- missing_skills: list
- experience_fit: strong/moderate/weak

## Acceptance Criteria
- [ ] Score returned within 3 seconds
- [ ] Cached response returned immediately
- [ ] Score range 0-100 enforced
- [ ] Validated on 10 test pairs
- [ ] Unit tests with mocked OpenAI

**Depends on:** #19, #14"

New-Issue "[AI] Implement 'Why Matched' explanation generator" `
    "backend,ai,P1-high" $m2 `
    "## Summary
Generate human-readable bullet points explaining job-resume match.

## Output Format
3-5 bullets with emoji indicators:
- Check: Strong match on Python, FastAPI
- Warning: Missing Kubernetes (preferred skill)
- X: 3 years experience vs 5+ required

## Requirements
- Bullets reference actual resume and JD content
- No hallucinated skills or experiences
- Returned as part of score API response

## Acceptance Criteria
- [ ] Explanations are specific to the actual resume/JD pair
- [ ] No hallucinated content
- [ ] Integrated into score response
- [ ] Unit tests with mocked OpenAI

**Depends on:** #20"

New-Issue "[FRONTEND] Resume upload and profile management UI" `
    "frontend,P1-high,needs-design" $m2 `
    "## Summary
Build the resume management page where users upload, view, and manage resumes.

## Components
- ResumeUploader: drag-and-drop zone, file picker, upload progress
- ResumeViewer: structured display (experience, skills, education)
- ResumeList: list of uploaded resumes with active selector
- Parsing progress indicator

## Acceptance Criteria
- [ ] File upload with visual progress
- [ ] Parsed sections display after upload
- [ ] Error shown for invalid file types
- [ ] Active resume selector works
- [ ] Delete confirmation modal

**Depends on:** #18, #19, #5"

New-Issue "[FRONTEND] Display match scores and skill gap indicators in job feed" `
    "frontend,P1-high" $m2 `
    "## Summary
Show match scores on job cards so users see relevance at a glance.

## Score Badge
- Green: score >= 70
- Yellow: score 40-69
- Red: score < 40
- Gray: no active resume

## Expanded Card
- Why Matched bullet points
- Matched skills (green chips) and missing skills (gray chips)
- Tailor Resume button

## Acceptance Criteria
- [ ] Score badge visible on all job cards
- [ ] Color coding correct per range
- [ ] Why Matched bullets visible on expansion
- [ ] Sort by score works
- [ ] Async loading does not block feed rendering

**Depends on:** #22, #15, #20, #21"

New-Issue "[TESTING] Unit and integration tests for AI match scoring pipeline" `
    "testing,ai,P2-medium" $m2 `
    "## Summary
Write comprehensive tests for resume parsing, match scoring, and explanation pipeline.

## Test Cases
### Resume Parser
- Parses standard chronological resume
- Parses functional resume format
- Handles sparse/minimal resume

### Match Scorer
- High-match pair returns score >= 80
- Low-match pair returns score <= 30
- Cache hit returns without OpenAI call
- Score always 0-100

### Match Explainer
- Returns at least 3 bullets
- No fabricated content
- Edge cases: perfect match, no skills match

## Acceptance Criteria
- [ ] >80% coverage of AI service layer
- [ ] Zero real OpenAI API calls in tests
- [ ] All tests pass in CI

**Depends on:** #19, #20, #21"

# ==================== PHASE 3 ====================
$m3 = "Phase 3 — AI Tailored Resume"

New-Issue "[AI] Implement job description requirement extractor" `
    "backend,ai,P0-critical" $m3 `
    "## Summary
Use OpenAI to extract structured requirements from a job description.

## Output: JobRequirements Model
- required_skills: List[str]
- preferred_skills: List[str]
- experience_years: Optional[int]
- experience_level: junior/mid/senior/lead
- responsibilities: List[str]
- keywords: List[str] (ATS-important terms)

## Implementation
- Cache result in Redis: key jd_req:{job_id}, TTL 24h
- Exposed via: GET /jobs/{job_id}/requirements

## Acceptance Criteria
- [ ] Extracts requirements accurately from 10 diverse JD formats
- [ ] Required vs preferred skills correctly distinguished
- [ ] Cached — same JD not re-processed within 24h
- [ ] Unit tests with mocked OpenAI

**Depends on:** #19"

New-Issue "[AI] Implement resume tailoring engine with ATS optimization and no-fabrication policy" `
    "backend,ai,P0-critical" $m3 `
    "## Summary
Core AI service that rewrites resume to match a specific job without inventing experiences.

## Endpoint
POST /resumes/{resume_id}/tailor/{job_id}

## Process
1. Fetch StructuredResume and JobRequirements
2. Map JD keywords to existing resume content
3. Rewrite/reorder experience bullets to highlight relevant skills
4. Inject JD keywords naturally where truthful
5. Rewrite summary section for job alignment

## Safety Rules (CRITICAL)
- Only rewrite/rephrase existing bullets — no new bullets
- If required skill is missing, do NOT add it — leave the gap
- Prompt tested against adversarial injection attempts

## Acceptance Criteria
- [ ] Tailored resume contains ONLY facts from original
- [ ] JD keywords appear naturally in tailored content
- [ ] Adversarial prompt tests pass
- [ ] Tested on 5 diverse JD/resume pairs
- [ ] Unit tests with mocked OpenAI

**Depends on:** #25, #19"

New-Issue "[DATABASE] Resume version history: storage and retrieval API" `
    "backend,database,P1-high" $m3 `
    "## Summary
Store and retrieve tailored resume versions, one per job per resume.

## Endpoints
- GET /resumes/{id}/versions — list all tailored versions
- GET /resumes/{id}/versions/{vid} — get specific version
- DELETE /resumes/{id}/versions/{vid} — delete version

## Business Rules
- Max 1 tailored version per (resume, job) pair
- Re-tailoring replaces existing version
- Cascade delete when parent resume deleted

## Acceptance Criteria
- [ ] Multiple versions stored per resume (different jobs)
- [ ] Re-tailoring replaces previous version
- [ ] Versions linked to correct job_id
- [ ] List endpoint paginated

**Depends on:** #26, #3"

New-Issue "[AI] Implement cover letter generation service" `
    "backend,ai,P1-high" $m3 `
    "## Summary
Generate a personalized job-specific cover letter from resume + job description.

## Endpoint
POST /jobs/{job_id}/cover-letter

## Tone Options
- professional: formal, achievement-focused
- enthusiastic: energetic, passion-forward
- concise: brief, 3 short paragraphs max

## No-Fabrication Policy
Only reference experiences from user's structured resume.

## Acceptance Criteria
- [ ] Cover letter references specific JD requirements
- [ ] Tone difference is clearly noticeable
- [ ] No fabricated experiences or metrics
- [ ] Stored and retrievable via API
- [ ] Unit tests with mocked OpenAI

**Depends on:** #25, #26"

New-Issue "[BACKEND] PDF and DOCX export service for tailored resumes and cover letters" `
    "backend,P1-high" $m3 `
    "## Summary
Convert tailored resumes and cover letters to downloadable PDF and DOCX formats.

## Endpoints
- GET /resumes/versions/{vid}/export?format=pdf|docx
- GET /jobs/{job_id}/cover-letter/export?format=pdf

## Technical Approach
- Resume JSON -> HTML -> PDF via weasyprint
- Resume JSON -> DOCX via python-docx
- Cover letter Markdown -> PDF via weasyprint

## ATS Formatting
- Single column layout
- Standard fonts (Arial, Calibri, Times New Roman)
- No tables, no images, clear section headings

## Acceptance Criteria
- [ ] PDF and DOCX downloadable and correctly formatted
- [ ] ATS-friendly format
- [ ] Export completes in < 5 seconds
- [ ] File names formatted: {company}_{title}_resume.pdf

**Depends on:** #26, #28"

New-Issue "[FRONTEND] Resume tailoring UI with before/after diff preview" `
    "frontend,P1-high,needs-design" $m3 `
    "## Summary
Build the UI for triggering AI resume tailoring and reviewing results.

## Flow
1. User clicks Tailor Resume on job card
2. Multi-step progress: Analyzing JD -> Reviewing resume -> Crafting version
3. Side-by-side comparison: original (left) vs tailored (right)

## Components
- TailoringProgress: animated steps indicator
- ResumeDiff: side-by-side with changes highlighted in green
- ExportButtons: Download PDF and Download DOCX
- RegenerateButton: re-triggers tailoring

## Acceptance Criteria
- [ ] Progress indicator visible during AI generation
- [ ] Side-by-side diff clearly shows changes
- [ ] Download buttons work for both formats
- [ ] Regenerate works and replaces previous version
- [ ] Loading state prevents double-submission

**Depends on:** #26, #27, #29, #5"

New-Issue "[FRONTEND] Cover letter editor UI with tone selector and editable draft" `
    "frontend,P1-high" $m3 `
    "## Summary
Build the cover letter generation and editing UI.

## Components
- ToneSelector: dropdown (Professional / Enthusiastic / Concise)
- GenerateButton: triggers AI generation with loading state
- CoverLetterEditor: rich text editor with markdown preview
- Auto-save every 30 seconds with Saved indicator
- DownloadButton: exports to PDF

## Acceptance Criteria
- [ ] Tone selector changes AI output noticeably
- [ ] Editor allows free-form editing
- [ ] Auto-save works (debounced 30s)
- [ ] Word count updates in real time
- [ ] PDF download reflects final edited text

**Depends on:** #28, #5"

New-Issue "[TESTING] Tests for no-fabrication policy in AI tailoring and cover letters" `
    "testing,ai,P2-medium" $m3 `
    "## Summary
Verify no-fabrication policy is enforced in AI tailoring and cover letter generation.

## Test Cases
### No-Fabrication Tests
- Tailored resume contains only facts from source resume
- Does not add new job titles or fake companies
- Cover letter does not mention metrics not in resume

### Adversarial Prompt Tests
- JD with prompt injection attempts -> system prompt override holds
- JD with fabrication requests -> rejected

### Quality Tests
- Keywords from JD appear in tailored resume
- Summary mentions top JD requirements

## Acceptance Criteria
- [ ] All no-fabrication tests pass
- [ ] Adversarial injection tests pass
- [ ] No real OpenAI API calls in tests

**Depends on:** #26, #28"

# ==================== PHASE 4 ====================
$m4 = "Phase 4 — Assisted Apply & Tracker"

New-Issue "[BACKEND] Application tracker: data model, status workflow, and CRUD API" `
    "backend,database,P0-critical" $m4 `
    "## Summary
Build the backend for tracking job applications through their entire lifecycle.

## Endpoints
- POST /applications — create application record
- GET /applications — list with pagination and status filter
- GET /applications/{id} — get single application
- PATCH /applications/{id} — update status, notes, follow_up_date
- DELETE /applications/{id} — delete application

## Status Workflow
saved -> applied -> interview -> offer -> rejected

## application_events table
Record every status change: id, application_id, from_status, to_status, changed_at

## Acceptance Criteria
- [ ] Full CRUD works correctly
- [ ] Every status change logged in application_events
- [ ] 404 for other users' applications
- [ ] Filter by status returns correct results
- [ ] Cursor-based pagination works

**Depends on:** #3, #4, #27"

New-Issue "[BACKEND] Apply Pack generation service (resume + cover letter + Q&A bundle)" `
    "backend,P1-high" $m4 `
    "## Summary
Bundle tailored resume, cover letter, and AI Q&A responses into a downloadable ZIP.

## Endpoint
POST /applications/{id}/apply-pack

## Bundle Contents
1. tailored_resume.pdf
2. cover_letter.pdf
3. application_qa.pdf — answers to common questions

## Q&A Topics
- Why do you want to work at {company}?
- Describe your experience with {top required skill}
- What is your greatest professional achievement?
- Why are you leaving your current role?

## Acceptance Criteria
- [ ] ZIP contains all 3 documents
- [ ] Q&A answers are job-specific
- [ ] No fabricated content in Q&A
- [ ] ZIP downloadable and opens correctly
- [ ] Download URL expires after 1 hour

**Depends on:** #26, #28, #33"

New-Issue "[FRONTEND] Apply Pack UI with download bundle and external apply link" `
    "frontend,P1-high" $m4 `
    "## Summary
Build the Apply Pack UI giving users everything needed to apply in one place.

## Components
- Generate Apply Pack button with progress indicator
- Download ZIP button
- Individual downloads: resume PDF, cover letter PDF, Q&A PDF
- Open Application Page: external link to apply_url (new tab)
- Compliance notice: Please review all documents before submitting

## UX Rules
- Never auto-submit anything — all actions require user click
- Compliance notice always visible
- Clicking apply link prompts status update to applied

## Acceptance Criteria
- [ ] Pack generates with progress indicator
- [ ] All download buttons work
- [ ] External apply link opens in new tab
- [ ] Compliance notice always visible
- [ ] Clicking apply link prompts status update

**Depends on:** #34, #5"

New-Issue "[FRONTEND] Application tracker UI (Kanban board and list view)" `
    "frontend,P1-high,needs-design" $m4 `
    "## Summary
Build the main application tracking dashboard with Kanban and list views.

## Kanban Board
Columns: Saved | Applied | Interview | Offer | Rejected

### Card Contents
- Job title and company
- Date applied, match score badge
- Days since last activity

### Interactions
- Drag-and-drop between columns (updates status via API)
- Click card: opens detail panel
- Quick actions: move to next stage, add note

## List View Toggle
- Sortable table: company, title, status, date, match score
- Bulk actions: update status, delete

## Acceptance Criteria
- [ ] Drag-and-drop updates status correctly
- [ ] Both Kanban and list views work
- [ ] Card detail panel shows all application info
- [ ] Filters and search work
- [ ] Responsive on tablet (768px+)

**Depends on:** #33, #5"

New-Issue "[FRONTEND] Application notes and follow-up reminder UI" `
    "frontend,P2-medium" $m4 `
    "## Summary
Add notes and follow-up date tracking to application detail panel.

## Components
- NotesEditor: free-text textarea with auto-save (debounced 2s)
- Saved indicator when note persisted
- FollowUpDatePicker: date + time picker
- Follow-up badge on Kanban card:
  - Blue: future date set
  - Orange: due within 3 days
  - Red: overdue

## Acceptance Criteria
- [ ] Notes save automatically without save button
- [ ] Follow-up dates display in user's local timezone
- [ ] Badge colors correct on Kanban cards
- [ ] Overdue badge visible without opening detail panel

**Depends on:** #36"

New-Issue "[BACKEND] Application insights and statistics API" `
    "backend,P2-medium" $m4 `
    "## Summary
Provide aggregated statistics about user's job search for insights dashboard.

## Endpoint
GET /insights

## Response Data
- total_saved, total_applied, total_interviews, total_offers
- response_rate (interviews / applied * 100)
- avg_match_score_applied
- applications_by_week: [{week, count}]
- status_breakdown: {applied: N, interview: N, ...}
- top_companies: [...]

## Performance
- Cache in Redis: key insights:{user_id}, TTL 1 hour
- Invalidate cache on any application status change

## Acceptance Criteria
- [ ] All stats computed correctly
- [ ] Response time < 500ms (cached)
- [ ] Cache invalidated on application change
- [ ] Response rate calculated correctly

**Depends on:** #33"

New-Issue "[FRONTEND] Application insights dashboard with charts and metrics" `
    "frontend,P2-medium" $m4 `
    "## Summary
Build the insights dashboard showing analytics about the user's job search.

## Components

### Summary Cards
Total Applied | Interview Rate | Offer Rate | Avg Match Score

### Charts (Recharts)
- Bar chart: applications per week (last 12 weeks)
- Pie chart: status breakdown
- Line chart: match score trend over time

### Lists
- Top 5 companies applied to
- Top 5 missing skills across applied jobs

## Acceptance Criteria
- [ ] Charts render correctly with real data
- [ ] Loading skeleton while fetching
- [ ] Empty state when 0 applications
- [ ] All charts responsive (mobile-friendly)
- [ ] Numbers match DB truth

**Depends on:** #38, #5"

# ==================== PHASE 5 ====================
$m5 = "Phase 5 — Advanced Connectors"

New-Issue "[CONNECTOR] Gmail job alerts connector with OAuth2 integration" `
    "connector,backend,auth,P3-low" $m5 `
    "## Summary
Connect users' Gmail accounts to automatically parse job alert emails.

## OAuth Flow
1. User clicks Connect Gmail in source settings
2. Redirect to Google OAuth2 consent screen
3. User grants read-only Gmail permission
4. Token stored encrypted in sources.config

## Email Parsing
- Filter by subject patterns: job alert, new jobs for, jobs matching
- Parse from: LinkedIn Job Alerts, Indeed Alerts
- Extract: job title, company, apply link from email body
- Mark processed emails to avoid re-parsing

## Requirements
- Requires Google Cloud project with Gmail API (setup documented)
- Read-only scope: gmail.readonly

## Acceptance Criteria
- [ ] OAuth flow completes successfully
- [ ] Job alerts parsed from LinkedIn and Indeed formats
- [ ] Token refresh works automatically
- [ ] Duplicate emails not re-processed
- [ ] Setup guide documented

**Depends on:** #8, #16"

New-Issue "[FRONTEND] Browser autofill extension scaffold (Chrome Manifest V3)" `
    "frontend,P3-low" $m5 `
    "## Summary
Create Chrome extension scaffold that displays Apply Pack content on job application pages.

## Directory: /browser-extension/

## Structure
- manifest.json (Manifest V3)
- background.js (service worker, connects to JobPilot API)
- content.js (detects application forms on Greenhouse, Lever, Workday)
- popup/popup.html, popup.js, popup.css

## Features (Scaffold Only)
- Detect job application pages
- Show popup with active Apply Pack documents
- Links for user to download and manually paste

## ToS Compliance
Only DISPLAYS documents for user to manually fill — NO automated form submission.

## Acceptance Criteria
- [ ] Extension loads in Chrome developer mode
- [ ] Popup shows on detected application pages
- [ ] Popup fetches and displays Apply Pack links
- [ ] No automated form submission

**Depends on:** #34"

New-Issue "[AI] Implement semantic embedding-based job matching with pgvector" `
    "backend,ai,P3-low" $m5 `
    "## Summary
Enhance job-resume matching with semantic vector similarity using OpenAI embeddings.

## Technical Approach
1. Generate text-embedding-3-small embeddings for resumes and JDs
2. Store in PostgreSQL using pgvector extension
3. Compute cosine similarity for ranking
4. GET /jobs?sort=semantic_match endpoint

## Database Changes
- Add pgvector extension to PostgreSQL
- Add embedding vector(1536) column to jobs and resumes tables
- Create HNSW index for fast approximate nearest-neighbor search

## Acceptance Criteria
- [ ] Embeddings generated and stored correctly
- [ ] Cosine similarity computed correctly
- [ ] Vector search returns results in < 500ms for 10,000 jobs
- [ ] Results are semantically relevant (manual eval)

**Depends on:** #20"

New-Issue "[BACKEND] Smart follow-up automation with in-app and email notifications" `
    "backend,P3-low" $m5 `
    "## Summary
Automatically remind users to follow up on applications based on set follow-up dates.

## notifications table
id, user_id, application_id, type, message, read, created_at

## Celery Task: send_follow_up_reminders (runs daily at 8am)
1. Query applications where follow_up_date = today or overdue
2. Create notifications record
3. Send email via SendGrid if user has email enabled
4. Never send duplicate notification for same application+date

## API
- GET /notifications — list unread notifications
- PATCH /notifications/{id}/read — mark as read

## Acceptance Criteria
- [ ] Notifications generated for due follow-ups
- [ ] Duplicate notifications NOT sent
- [ ] Email sends when enabled
- [ ] Notifications marked as read correctly

**Depends on:** #33, #16"

New-Issue "[FRONTEND] Advanced analytics dashboard with career trend insights" `
    "frontend,P3-low" $m5 `
    "## Summary
Extend insights dashboard with deeper career trend analytics.

## New Sections

### Skill Demand Trends
- Skills appearing most in applied jobs
- Radar chart: your skills vs market demand

### Salary Intelligence
- Salary range distribution of applied jobs
- Match score vs salary correlation

### Application Intelligence
- Average time from applied to interview
- Best day of week for applications
- Company size breakdown

### Export
- Export Report button: PDF summary with all charts

## Acceptance Criteria
- [ ] All chart sections render correctly
- [ ] Data is accurate (manual validation)
- [ ] PDF export includes all charts
- [ ] Empty states for insufficient data

**Depends on:** #39"

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host " ALL DONE!" -ForegroundColor Green
Write-Host " Created: 17 labels, 6 milestones, 44 issues" -ForegroundColor Green
Write-Host " View at: https://github.com/$REPO/issues" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
