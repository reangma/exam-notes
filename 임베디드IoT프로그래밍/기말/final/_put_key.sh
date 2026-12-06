#!/bin/sh
# Pi 에서만 실행: ~/10_quiz 의 API 키를 ~/final 의 placeholder 자리에 채워 넣음
# (PC/GitHub 에는 키가 없고, Pi 에만 키가 들어감)
KEY=$(grep -ho "encoded_key *= *'[^']*'" ~/10_quiz/*.py 2>/dev/null | head -n1 | sed "s/.*'\(.*\)'/\1/")
if [ -z "$KEY" ]; then
  echo "키를 못 찾음: ~/10_quiz/*.py 의 encoded_key 확인"; exit 1
fi
FILES=$(grep -rl --include='*.py' "여기에_일반인증키(Encoding)_붙여넣기" ~/final)
for f in $FILES; do
  sed -i "s|여기에_일반인증키(Encoding)_붙여넣기|$KEY|" "$f"
  echo "키 넣음: $f"
done
