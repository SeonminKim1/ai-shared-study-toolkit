#!/bin/zsh
# posts/<slug>/post.html → posts/<slug>/preview.html 생성 후 브라우저로 열기
# 미리보기에서 '복사' 버튼을 누르면 본문이 서식째 클립보드에 들어감 → 티스토리 기본모드에 Cmd+V
# 본문의 [이미지: 파일명 / 캡션] 중 같은 폴더에 파일이 있으면 위쪽에 이미지별 복사 버튼을 만듦 ('복사' 버튼은 글만 복사)
set -e
ROOT="${TISTORY_ROOT:-$PWD}"  # posts/ 가 있는 작업 폴더 (기본: 현재 디렉터리)
SLUG="${1:?usage: preview.sh <slug> [--no-open]}"
DIR="$ROOT/posts/$SLUG"
[[ -f "$DIR/post.html" ]] || DIR="$ROOT/archive/$SLUG/post"  # 발행 끝난 글은 archive/<slug>/post/
FILE="$DIR/post.html"
[[ -f "$FILE" ]] || { echo "not found: $ROOT/posts/$SLUG/post.html (archive/$SLUG/post/ 에도 없음)" >&2; exit 1; }
OUT="$DIR/preview.html"
TITLE=$(grep -m1 -E '^1\. ' "$DIR/meta.md" 2>/dev/null | sed -E 's/^1\. //; s/ ←.*//' || true)
# 이미지별 복사 버튼 (본문에 나온 순서, 같은 파일은 한 번만). file:// 에서는 파일을 읽을 수 없어 버튼에 심어 둔다
IMGS=""; N=0
while IFS= read -r NAME; do
  [[ -n "$NAME" && -f "$DIR/$NAME" ]] || continue
  case "${NAME:e:l}" in png) MIME=png;; jpg|jpeg) MIME=jpeg;; gif) MIME=gif;; webp) MIME=webp;; *) continue;; esac
  N=$((N+1))
  IMGS+="<button class=\"img\" data-src=\"data:image/$MIME;base64,$(base64 -i "$DIR/$NAME" | tr -d '\n')\">$N. $NAME</button>"
done < <(perl -CSD -Mutf8 -ne 'while (/\[이미지:\s*([^\]\/<>"&]+?\.(?:png|jpe?g|gif|webp))\s*(?=[\/\]])/gi) { print "$1\n" unless $seen{$1}++ }' "$FILE")
[[ -z "$IMGS" ]] || IMGS="<div class=\"imgs\">이미지 복사: $IMGS</div>"
{
cat <<HEAD
<!doctype html>
<html lang="ko"><head><meta charset="utf-8">
<title>${TITLE:-$SLUG}</title>
<style>
body { margin: 0; background: #f4f4f4; font-family: -apple-system, "Apple SD Gothic Neo", sans-serif; color: #333; }
.top { position: sticky; top: 0; background: #fff; border-bottom: 1px solid #ddd; }
.bar { display: flex; gap: 12px; align-items: center; padding: 12px 24px; }
.bar button { padding: 8px 20px; font-size: 15px; border: 0; border-radius: 6px; background: #43587F; color: #fff; cursor: pointer; }
.bar .msg { color: #2a7a2a; font-size: 14px; }
.bar .title { font-weight: 600; flex: 1; }
.imgs { display: flex; flex-wrap: wrap; gap: 6px; align-items: center; padding: 0 24px 10px; font-size: 13px; }
.imgs button { padding: 4px 10px; font-size: 13px; border: 1px solid #43587F; border-radius: 6px; background: #fff; color: #43587F; cursor: pointer; }
.imgs button.done { background: #e8edf5; }
#post { max-width: 760px; margin: 24px auto; padding: 32px 40px; background: #fff; line-height: 1.7; font-size: 16px; }
#post pre { background: #f6f8fa; padding: 12px 16px; overflow-x: auto; font-size: 14px; }
#post code { font-family: Menlo, monospace; }
#post table td { padding: 6px 10px; border: 1px solid #ccc; }
#post blockquote { margin: 0; padding: 4px 16px; border-left: 4px solid #ccc; color: #555; }
</style></head><body>
<div class="top"><div class="bar"><span class="title">${TITLE:-$SLUG}</span><span class="msg" id="msg"></span><button id="copy">복사</button></div>$IMGS</div>
<article id="post">
HEAD
cat "$FILE"
cat <<'TAIL'
</article>
<script>
document.getElementById('copy').addEventListener('click', () => {
  const post = document.getElementById('post');
  const onCopy = (e) => {
    e.clipboardData.setData('text/html', post.innerHTML);
    e.clipboardData.setData('text/plain', post.innerText);
    e.preventDefault();
  };
  document.addEventListener('copy', onCopy);
  const ok = document.execCommand('copy');
  document.removeEventListener('copy', onCopy);
  document.getElementById('msg').textContent = ok ? '복사됨 - 티스토리 기본모드에 Cmd+V' : '복사 실패 - 본문을 직접 선택해 복사하세요';
});
// 이미지 한 장 복사. 클립보드는 PNG만 받으므로 jpg 등도 PNG로 바꿔 넣음
document.querySelectorAll('.imgs button').forEach((b) => b.addEventListener('click', async () => {
  const msg = document.getElementById('msg');
  try {
    const img = new Image();
    img.src = b.dataset.src;
    await img.decode();
    const c = document.createElement('canvas');
    c.width = img.naturalWidth; c.height = img.naturalHeight;
    c.getContext('2d').drawImage(img, 0, 0);
    const blob = await new Promise((r) => c.toBlob(r, 'image/png'));
    await navigator.clipboard.write([new ClipboardItem({ 'image/png': blob })]);
    b.classList.add('done');
    msg.textContent = b.textContent + ' 복사됨 - 넣을 자리에 Cmd+V';
  } catch (e) {
    msg.textContent = '이미지 복사 실패: ' + e.message;
  }
}));
</script>
</body></html>
TAIL
} > "$OUT"
[[ "$2" == "--no-open" ]] || open "$OUT"
echo "preview: $OUT"
