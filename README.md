# AI_Setting

**Claude Code 환경을 새 기계에 그대로 옮기기 위한 저장소 — 설치 스크립트 하나 + 직접 만든 스킬 11개.**
Claude Code 설치부터 전역 설정(`CLAUDE.md`, `settings.json`), 스킬 11개, 플러그인 3개까지 한 명령으로 끝낸다.

> One-command setup for Claude Code on a new machine: global `CLAUDE.md` + `settings.json`,
> 11 self-made agent skills, and three community plugin marketplaces.
> Existing files are never overwritten unless you pass `--force` / `-Force` (backed up with a date suffix first).
> MIT-0 licensed.

- 버전: v1.0 (2026-12-25)
- 라이선스: **MIT-0** (`LICENSE`, Copyright 2026 Bridge Labs)

---

## 쓰는 법

Linux / macOS:

```bash
git clone https://github.com/SHUN3225/ai-setting-public.git
cd ai-setting-public && ./install.sh          # 이미 있는 것은 넘어감
# 덮어쓰려면: ./install.sh --force
```

Windows (PowerShell):

```powershell
git clone https://github.com/SHUN3225/ai-setting-public.git
cd ai-setting-public
powershell -ExecutionPolicy Bypass -File .\install.ps1        # 이미 있는 것은 넘어감
# 덮어쓰려면: powershell -ExecutionPolicy Bypass -File .\install.ps1 -Force
```

**이미 있는 것은 건드리지 않고 넘어간다.** 덮어쓰려면 `--force` / `-Force`.
덮어쓸 때는 `*.bak-<날짜>`로 백업한다. 대상 경로는 `~/.claude`이고 `CLAUDE_HOME` 환경변수로 바꿀 수 있다.

끝나면 `claude`를 실행해 로그인한다.

## 스크립트가 하는 일

| 단계 | 내용 |
|---|---|
| 1 | `claude`가 없으면 `npm i -g @anthropic-ai/claude-code`로 설치 |
| 2 | `claude/CLAUDE.md`, `claude/settings.json`을 `~/.claude`에 복사 |
| 3 | 스킬 11개(`claude/skills/*`)를 `~/.claude/skills`에 복사 |
| 4 | 공개 마켓플레이스 3개 등록 + 플러그인 3개 설치, caveman statusLine 경로 연결(Windows) |

4단계에서 설치하는 플러그인은 이 저장소에 포함된 것이 아니라 각자의 공개 저장소에서 내려받는다.

- [JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman) — `caveman@caveman`
- [affaan-m/everything-claude-code](https://github.com/affaan-m/everything-claude-code) — `everything-claude-code@everything-claude-code`
- [forrestchang/andrej-karpathy-skills](https://github.com/forrestchang/andrej-karpathy-skills) — `andrej-karpathy-skills@karpathy-skills`

## 스킬 11개 한눈에 보기

| 스킬 | 하는 일 | 실행 | 전제 |
|---|---|---|---|
| `tp` | **AutoFlow Plan** — `/all-plan`으로 협업 설계한 뒤 `.ccb/todo.md`·`.ccb/state.json`·`.ccb/plan_log.md` 생성 | `/tp` | Codex, `/all-plan`, `/file-op` |
| `tr` | **AutoFlow Run** — 현재 단계를 실행. Claude는 plan mode에 머물고 Codex가 파일 I/O 수행, 자동루프 데몬 연동 | `/tr` | Codex, `tp`, `review`, `file-op` |
| `all-plan` | **협업 기획** — `designer`·`inspiration`·`reviewer` 역할로 요구사항 5축 정리, Rubric A 7.0점 이상까지 최대 3회 보정 | `/all-plan` | `/ask` (provider) |
| `review` | **이중 리뷰** — 단계/과제 완료를 Claude + 교차 리뷰어(기본 Codex)로 검증 | `/review` | `/ask` |
| `file-op` | **파일 I/O 위임** — `FileOpsREQ`/`FileOpsRES` JSON 프로토콜로 파일 수정을 Codex에 위임 | `/file-op <JSON>` | `ask` (Codex) |
| `ask` | **다른 AI에 비동기 위임** — gemini / codex / opencode / droid에 요청을 보내고 바로 턴 종료 | `/ask <provider> <요청>` | `ask` 헬퍼 |
| `pend` | **최신 응답 보기** — 지정한 provider의 마지막 응답 확인 (`pend <provider> [N]`) | `/pend <provider> [N]` | `pend` 헬퍼 |
| `cping` | **연결 점검** — provider(gemini/codex/opencode/droid/claude) 연결 확인 | `/cping <provider>` | `ccb-ping` |
| `mounted` | **마운트 상태** — 세션+데몬이 살아 있는 provider 목록을 JSON으로 출력 | `ccb-mounted` | `ccb-mounted` |
| `autonew` | **새 세션** — provider 터미널 패널에 `/new`를 보내 세션 초기화 | `/autonew <provider>` | `autonew` 헬퍼 |
| `continue` | **이어하기** — 현재 프로젝트 `./.ccb/history/`에서 가장 최신 전이 Markdown을 `@file`로 첨부 | `/continue` | — |

> **전제 메모**: `tp`·`tr`·`file-op`·`review`·`all-plan`은 Codex CLI와 로컬 CCB 헬퍼
> (`ask`, `ccb-ping`, `ccb-mounted`, `pend`, `autonew`), 그리고 `~/.claude/skills/docs/{formats,protocol}.md`
> 문서를 전제로 동작한다. 이 문서·헬퍼는 이 저장소에 포함되지 않는다. 단독으로 쓰려면 `ask`·`cping`·`pend`·`mounted`·`autonew`·`continue`처럼
> 헬퍼 하나만 필요한 스킬부터 쓰는 편이 낫다.

## 들어 있는 것

| 경로 | 내용 |
|---|---|
| `claude/CLAUDE.md` | 전역 코딩 규칙 (4원칙 + 선택: Moli 웹 접근) |
| `claude/settings.json` | 모델·권한·플러그인·테마 |
| `claude/skills/` | 직접 만든 스킬 11개 (`tp` `tr` `ask` `review` `continue` `all-plan` `file-op` `cping` `mounted` `pend` `autonew`) |
| `project-templates/lean-context/` | 프로젝트별 컨텍스트 절약 템플릿 |
| `install.sh` / `install.ps1` | 설치 스크립트 (셸 / PowerShell) |
| `LICENSE` | MIT-0 |

### 포함하지 않은 외부 스킬: Moli 3종

원래 개인 환경에는 Moli CLI용 스킬 3개(`moli-webfetch`, `moli-websearch`, `moli-cdp-server`)가 함께 있었다.
이들은 외부 프로젝트 **lexmount/moli**([https://github.com/lexmount/moli](https://github.com/lexmount/moli), Apache-2.0)에서 온 것이라
라이선스 고지·출처 표기를 동봉해야 재배포할 수 있어, **이 정리본에서는 제외**했다.
필요하면 원본 저장소에서 Moli와 해당 스킬을 직접 받아 설치하라.

- Moli 저장소: https://github.com/lexmount/moli
- 관련 `CLAUDE.md` 5번 규칙은 "선택(Moli)" 항목으로 남겨 두었고, Moli 스킬이 없으면 그냥 기본 WebFetch/WebSearch를 쓰면 된다.

## 일부러 뺀 것

- **`.credentials.json`** — 계정 인증 토큰이라 올리면 저장소를 볼 수 있는 사람이 계정을 그대로 쓸 수 있다. `.gitignore`에서도 막았다. 새 기계에서는 직접 로그인한다.
- `statusLine` — 값이 플러그인 캐시 해시가 박힌 절대경로다. 설치 스크립트가 그 기계의 경로를 찾아 넣는다.
- `skipDangerousModePermissionPrompt` — "bypass 권한 경고를 이미 수락했다"는 표시. 새 기계에서 한 번 직접 수락하는 편이 낫다.
- `settings.local.json` — 특정 파일 경로가 박힌 일회성 권한이라 옮길 값이 없다.
- `plugins/`, `sessions/`, `history.jsonl` — 설치·실행 과정에서 다시 만들어진다.

## lean-context 템플릿

`everything-claude-code`는 스킬 460개와 에이전트 221개를 붙인다. 그 목록이 매 API 호출마다
컨텍스트에 실린다. 안 쓰는 프로젝트에서는 꺼서 아낀다.

```bash
mkdir -p <프로젝트>/.claude
cp project-templates/lean-context/.claude/settings.json <프로젝트>/.claude/
```

그 프로젝트에서만 꺼진다. 되돌리려면 그 파일을 지우고 세션을 다시 연다.
끄면 `/code-review`, `/plan` 같은 그 플러그인의 슬래시 명령도 함께 사라진다.

## 알아둘 것

- 플러그인 목록은 **세션 시작 때** 읽는다. 설치·변경 후에는 세션을 새로 연다.
- 자동 동기화가 아니다. `~/.claude`를 고치면 이 저장소에 복사해 다시 커밋해야 한다.
- `install.ps1`은 UTF-8 BOM으로 저장돼 있다. PowerShell 5.1이 BOM 없는 한글 스크립트를 ANSI로 읽어 깨뜨리기 때문이다. 편집할 때 BOM을 지우지 않는다.
- 이 정리본(v1.0)에서 원본에 중복으로 들어 있던 중첩 폴더(`references/references`, `scripts/scripts`, `templates/templates`, `agents/agents`)를 제거했다(내용이 완전히 같은 사본이었다).

## 라이선스

MIT-0 (`LICENSE`). 출처 표기 없이 자유롭게 사용·복제·수정·배포할 수 있다.
외부 플러그인과 Moli는 각자의 라이선스를 따른다.
