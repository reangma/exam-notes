#-*-coding:utf-8-*-
# 기능: PWM 주파수로 부저 도레미파솔라시도
# 핀:   부저 18
# URL:  -
# 키워드: 부저 buzzer PWM 주파수 ChangeFrequency 음계 도레미
# 실행: ~/final/py 06_pwm_buzzer.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec6_GPIO_Sensors/PWM_Buzzer.py)

# =====================================================================
# [PWM_Buzzer.py] PWM 주파수를 바꿔서 부저로 도레미파솔라시도 연주
#
# 핵심 개념
#  - 부저에서는 PWM "주파수 = 소리의 높이(음계)"
#      262Hz = 도, 294Hz = 레 ... 523Hz = 높은 도
#  - 듀티비는 소리의 세기/음색에 영향 (여기선 10%로 고정, 0이면 소리 안 남)
#  - LED(PWM_LED.py)는 "듀티비"를 바꿔서 밝기 조절, 부저는 "주파수"를 바꿔서 음 조절
#  - ChangeFrequency()도 ChangeDutyCycle()처럼 값만 바꾸고 바로 리턴 (비동기식)
#    → 한 음을 얼마나 길게 낼지는 time.sleep(speed)가 정함
# =====================================================================
# 필요한 라이브러리를 불러옴
import RPi.GPIO as GPIO
import time

# 사용할 GPIO 핀 번호 설정
bz_pin = 18

# 불필요한 warning 제거, GPIO핀의 번호 모드 설정
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)

# GPIO 18번 핀을 출력으로 설정
GPIO.setup(bz_pin, GPIO.OUT)

# PWM 인스턴스 p를 만들고 GPIO 18번을 PWM 핀으로 설정하고 주파수는 100Hz으로 설정
# (시작 주파수일 뿐, 아래 반복문에서 계속 바뀜)
p = GPIO.PWM(bz_pin, 100)

# 4옥타브 도~시, 5옥타브 도의 주파수
Frq = [ 262, 294, 330, 349, 392, 440, 493, 523 ]
speed = 0.5                                      # 음과 음 사이의 연주시간 설정 (0.5초)

p.start(10)                                # duty cycle을 10으로 설정하여 PWM 시작 (이때부터 소리 남)

try:
    while 1:
        for fr in Frq:
            p.ChangeFrequency(fr)          # 주파수 변경 = 음 바꾸기 (바로 다음 줄로 넘어감)
            time.sleep(speed)              # speed 초만큼 딜레이 (0.5s) = 이 음을 0.5초 동안 유지
except KeyboardInterrupt:                  # 키보드 Ctrl+C 눌렀을때 예외발생
    pass                                   # 무한반복을 빠져나와 아래의 코드를 실행

p.stop()                                   # PWM 종료 (소리 멈춤)
GPIO.cleanup()                             # GPIO 설정 초기화
