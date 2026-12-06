#-*-coding:utf-8-*-
# 기능: 조도센서(LDR) 값을 MCP3008 로 읽기
# 핀:   LDR → MCP3008 CH0
# URL:  -
# 키워드: LDR 조도 빛 밝기 어두움 MCP3008 readadc
# 실행: ~/final/py 11_ldr.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec6_GPIO_Sensors/LDR.py)

# =====================================================================
# [LDR.py] 조도 센서(LDR, 빛에 따라 저항이 변하는 소자) 값을 MCP3008로 읽기
#
# 핵심 개념
#  - LDR은 밝을수록 저항이 작아지고, 어두울수록 저항이 커짐
#  - 저항 변화 → (다른 저항과 전압 분배) → 전압 변화 → MCP3008이 0~1023 숫자로 변환
#  - 밝을 때 값이 커지는지 작아지는지는 LDR을 3.3V 쪽에 연결했는지 GND 쪽에 연결했는지에 따라 반대가 됨
#    → 손으로 가려 보면서 어느 방향인지 확인
#  - 코드 구조는 MCP_3008.py와 완전히 같고, 연결한 센서만 다름
#    (readadc() 함수와 SPI 설명은 MCP_3008.py 맨 위 주석 참고)
# =====================================================================
# 필요한 라이브러리를 불러옴
import spidev
import time

# 딜레이 시간(센서 측정 간격)
delay = 0.5
# MCP3008 채널중 센서에 연결한 채널 설정
ldr_channel = 0

# SPI 인스턴스 spi 생성
spi = spidev.SpiDev()
# SPI 통신 시작
spi.open(0,0)
# SPI 통신 속도 설정
spi.max_speed_hz = 100000

# MCP3008의 0~7까지 8개의 채널에 입력된 아날로그 전압값을 MCP3008이 디지털값으로 변환하여 SPI 통신을 통해
# MCP3008에서 라즈베리 파이로 읽어옴
def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1
    r = spi.xfer2([1, (8+adcnum) << 4, 0]) # MCP3008의 adcnum번 채널에 입력된 아날로그 전압값을 MCP3008이 디지털로
                                           # 변환한 값을 SPI 통신을 통해 라즈베리 파이로 읽어옴
    data = ((r[1] & 3) << 8) + r[2]    # data: MCP3008를 통해 아날로그 전압값을 디지털로 변환한 값
    return data # r[0]은 무시됨, r[1]의 하위 2비트는 ADC 값의 상위 2비트가 되고 r[2]의 8비트는 ACD 데이터의 하위 8비트가 됨
                # 이 비트들을 합쳐서 총 10비트의 데이터가 최종적으로 MCP3008를 통해 아날로그 전압값을 디지털로 변환한 값이 됨

while True:
    # readadc 함수로 ldr_channel의 SPI 데이터를 읽어옴
    ldr_value = readadc(ldr_channel) # ldr_value: MCP3008를 통해 아날로그 전압값을 디지털로 변환한 값 (0~1023)
    print("-----------------------------")
    print("LDR Value: %d"%(ldr_value))
    time.sleep(delay) # delay 시간만큼 기다림
