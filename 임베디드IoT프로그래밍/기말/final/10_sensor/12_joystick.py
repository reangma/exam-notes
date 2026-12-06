#-*-coding:utf-8-*-
# 기능: 조이스틱 X, Y, SW 값을 MCP3008 로 읽기
# 핀:   SW CH0  Y CH1  X CH2
# URL:  -
# 키워드: 조이스틱 joystick X축 Y축 스위치 MCP3008
# 실행: ~/final/py 12_joystick.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec6_GPIO_Sensors/Joystick.py)

# =====================================================================
# [Joystick.py] 조이스틱의 X축, Y축, 스위치 값을 MCP3008로 읽기
#
# 핵심 개념
#  - 조이스틱 = 가변저항 2개(X축, Y축) + 누르는 버튼 1개
#  - X, Y는 아날로그 → MCP3008 채널 2개로 읽음 (0 ~ 1023)
#      가운데(손 뗌) ≈ 512 근처, 한쪽 끝 ≈ 0, 반대쪽 끝 ≈ 1023
#  - 스위치(SW)도 ADC 채널로 읽음 → 누르면 0 근처, 안 누르면 큰 값
#  - 채널 하나만 읽던 MCP_3008.py와 달리, readadc()를 채널 번호만 바꿔서 3번 호출하는 구조
#    (readadc() 함수와 SPI 설명은 MCP_3008.py 맨 위 주석 참고)
# =====================================================================
import spidev
import time

delay = 0.5                 # 측정 간격 0.5초

# MCP3008 채널 설정 (조이스틱의 각 핀을 MCP3008 어느 채널에 꽂았는지)
sw_channel = 0
vrx_channel = 2
vry_channel = 1

spi = spidev.SpiDev()       # SPI 인스턴스 생성
spi.open(0,0)               # SPI 통신 시작
spi.max_speed_hz = 100000   # SPI 통신 속도 설정

# adcnum번 채널의 아날로그 전압을 0~1023 디지털 값으로 읽어 옴
def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1

    r = spi.xfer2([1, (8+adcnum) << 4, 0])
    data = ((r[1] & 3) << 8) + r[2]
    return data

while True:
    # 스위치, X, Y 축 포지션에 따른 디지털 전압값
    sw_val = readadc(sw_channel)
    vrx_pos = readadc(vrx_channel)
    vry_pos = readadc(vry_channel)

    # 화면 출력
    print("X : {}, Y: {}, SW: {}".format(vrx_pos,vry_pos,sw_val))
    time.sleep(delay)
