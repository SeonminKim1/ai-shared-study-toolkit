# ai-shared-study-toolkit

학습과 블로그 글쓰기에 쓰는 Claude Code 스킬 모음. 저장소에 `.claude` 서브모듈로 붙여 쓴다.
개발용 스킬은 [ai-shared-dev-toolkit](https://github.com/SeonminKim1/ai-shared-dev-toolkit)에 있다.

```sh
git submodule add https://github.com/SeonminKim1/ai-shared-study-toolkit.git .claude
```

| 명령 | 하는 일 |
|---|---|
| `/learning-examples <라이브러리>` | 라이브러리 학습용 예제(`ex1.*`, `ex2.*` …)를 계획하고 단계별로 작성 |
| `/interview-note [재료]` | 면접 질문·이력서·공부한 주제를 기술면접 카드 노트로 정리 (개인용). [사용법](skills/interview-note/README.md) |
| `/tistory-post <slug>` | 소재(.md/PDF)로 티스토리 붙여넣기용 글 생성 (개인용, macOS). [사용법](skills/tistory-post/README.md) |

## 업데이트
```sh
git submodule update --remote .claude
```
Claude를 켤 때 자동으로 갱신하려면 [hooks/README.md](hooks/README.md)를 참고한다.

## 개발 툴킷에서 옮기기
`.claude`가 ai-shared-dev-toolkit을 가리키는 저장소는 주소만 바꾼다.
```sh
git submodule set-url .claude https://github.com/SeonminKim1/ai-shared-study-toolkit.git
git submodule update --init --remote .claude
git add .gitmodules .claude
```

## 고칠 때
- 저장소 루트가 곧 `.claude/` 내용이 된다. 루트에 `CLAUDE.md`를 두지 않는다.
- 스킬은 `skills/<이름>/SKILL.md`, 사람용 설명은 `skills/<이름>/README.md`에 둔다.
- 스킬 전용 훅은 스킬 frontmatter에 등록한다. `settings.json`에는 권한만 둔다.
- 문서는 한국어로, 핵심만 짧게 쓴다.
