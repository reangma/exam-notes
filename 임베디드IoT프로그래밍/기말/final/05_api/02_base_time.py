#-*-coding:utf-8-*-
# 기능: 오늘 날짜/시각으로 base_date, base_time 만들기
# 핀:   -
# URL:  -
# 키워드: base_date base_time 오늘 날짜 datetime now strftime timedelta 40분
# 실행: ~/final/py 02_base_time.py   (종료 Ctrl+C)
# (정리 파일의 ex_v6_forecast_today 에서 자동 생성)

from datetime import datetime, timedelta

now = datetime.now()
if now.minute < 40:                        # 초단기실황은 매시 정각 자료가 약 40분 이후 제공
    now = now - timedelta(hours=1)
base_date = now.strftime("%Y%m%d")         # 예) 20261206
base_time = now.strftime("%H00")           # 예) 1400
print("base_date =", base_date, " base_time =", base_time)
