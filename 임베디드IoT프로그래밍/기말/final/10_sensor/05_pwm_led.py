#-*-coding:utf-8-*-
# 기능: PWM 듀티비로 LED 밝기 서서히 밝게/어둡게
# 핀:   LED 20 (PWM 50Hz)
# URL:  -
# 키워드: PWM LED 밝기 듀티비 ChangeDutyCycle fade 1Hz 깜빡
# 실행: ~/final/py 05_pwm_led.py   (종료 Ctrl+C)
# 메모: ~/docs 원본의 듀티 1000 실험 부분을 슬라이드 원본 fade 코드로 바꿈
# (원본: ~/docs/Lec6_GPIO_Sensors/PWM_LED.py)

# =====================================================================
# [PWM_LED.py] PWM으로 LED 밝기 조절하기
#
# 핵심 개념 ─ PWM(Pulse Width Modulation)
#  - 핀을 아주 빠르게 켜고/끄기를 반복해서 "평균 전압"을 조절하는 방법
#  - 주파수(Hz) : 1초에 켜고/끄기를 몇 번 반복하는지   (주기 = 1 / 주파수)
#  - 듀티비(%)  : 한 주기 중에서 "켜져 있는 시간의 비율" (0 ~ 100 만 가능)
#
#      주파수   주기     듀티비   눈에 보이는 결과
#      50Hz    0.02초    50     0.01초 켜짐/0.01초 꺼짐 → 너무 빨라서 "절반 밝기"로 보임
#      50Hz    0.02초   100     계속 켜짐 → 최대 밝기
#      1Hz     1초       50     0.5초 켜짐/0.5초 꺼짐 → 눈에 보이는 "깜빡임"
#
#  - 듀티비 100 은 "1초 동안 켜짐"이 아니라 "계속 켜짐"을 뜻함
#    얼마 동안 켜져 있을지는 다음 ChangeDutyCycle()까지의 시간 = time.sleep()이 정함
#
# 핵심 개념 ─ PWM은 비동기식
#  - p.start() 하는 순간 RPi.GPIO 내부에 별도 스레드가 생겨서 핀을 계속 켜고/끔
#  - p.ChangeDutyCycle() 은 "설정값만 바꾸고 바로 다음 줄로" 넘어감 (기다리지 않음)
#    → 그래서 PWM 깜빡임 중에도 메인 코드는 센서 측정 등 다른 일을 할 수 있음
#  - p.stop() 으로 이 스레드를 멈춤 → 프로그램 끝에서 꼭 호출
#  - RPi.GPIO의 PWM은 "소프트웨어" PWM이라 CPU가 바쁘면 타이밍이 약간 흔들릴 수 있음
# =====================================================================
# 필요한 라이브러리를 불러옵니다.
import RPi.GPIO as GPIO
import time

# 사용할 GPIO 핀 번호 설정
led_pin = 20

# 불필요한 warning 제거, GPIO핀의 번호 모드 설정
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)

# GPIO 20번(led_pin) 핀을 출력으로 설정 (슬라이드 원문: "GPIO 18번")
GPIO.setup(led_pin, GPIO.OUT)

# PWM 인스턴스 p를 만들고 GPIO 20번(led_pin)을 PWM 핀으로 설정하고 주파수는 50Hz으로 설정
# (50Hz는 깜빡임이 눈에 안 보일 만큼 빠름 → 듀티비로 "밝기"를 조절하는 용도)
p = GPIO.PWM(led_pin, 50)

# duty cycle을 0으로 설정하여 PWM 시작 (이때부터 백그라운드 스레드가 동작, 0이라 아직 꺼진 상태)
p.start(0)

# [슬라이드 원본 예제] 밝기가 서서히 밝아졌다 어두워지기를 반복 (한 번 올라가는 데 21단계 x 0.1초 = 약 2초)
try:
    while 1:
        for dc in range(0, 101, 5):     # dc의 값은 0에서 100까지 5만큼 증가
            p.ChangeDutyCycle(dc)       # dc의 값으로 duty cycle 변경
            time.sleep(0.1)             # 0.1초 딜레이
        for dc in range(100, -1, -5):   # dc의 값은 100에서 0까지 5만큼 감소
            p.ChangeDutyCycle(dc)       # dc의 값으로 duty cycle 변경
            time.sleep(0.1)             # 0.1초 딜레이
except KeyboardInterrupt:               # 키보드 Ctrl+C 눌렀을 때 예외발생
    pass                                # 무한반복을 빠져나와 아래의 코드를 실행

# [1초 켜고 1초 끄기로 바꾸려면] PWM(led_pin, 1) + p.ChangeDutyCycle(50)  또는  아래처럼
#     p.ChangeDutyCycle(100); time.sleep(1); p.ChangeDutyCycle(0); time.sleep(1)
#     ⚠ 듀티비는 0~100 만 가능 (1000 넣으면 ValueError)
p.stop()                                # PWM 종료 (백그라운드 스레드 정지)
GPIO.cleanup()                          # GPIO 설정을 초기화
