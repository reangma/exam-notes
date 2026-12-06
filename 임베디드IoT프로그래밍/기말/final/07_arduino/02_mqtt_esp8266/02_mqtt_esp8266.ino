// 기능: inTopic 구독('1' → 내장 LED ON, '0' → OFF) + 2초마다 outTopic 에 hello world #N 게시 (강의 예제)
// 핀:   내장 LED (BUILTIN_LED, active LOW → LOW 가 켜짐)
// 토픽: 구독 inTopic / 게시 outTopic
// 키워드: 아두이노 NodeMCU MQTT PubSubClient WiFi ssid password mqtt_server callback publish subscribe
// 업로드: Tools > Board > NodeMCU 1.0 (ESP-12E Module), Tools > Port > COM#, → 버튼
// (정리 파일의 NODEMCU_* 에서 자동 생성)

#include <ESP8266WiFi.h>
#include <PubSubClient.h>

const char* ssid = "100685_HOTSPOT";         // WiFi 이름 (2.4GHz 여야 함)
const char* password = "ad123456789!";       // WiFi 암호
const char* mqtt_server = "192.168.137.76";  // MQTT server(broker) = 라즈베리파이 IP

WiFiClient espClient;
PubSubClient client(espClient);
unsigned long lastMsg = 0;
#define MSG_BUFFER_SIZE (50)
char msg[MSG_BUFFER_SIZE];
int value = 0;

void setup_wifi() {                          // WiFi 연결
  delay(10);
  Serial.println();
  Serial.print("Connecting to ");
  Serial.println(ssid);
  WiFi.mode(WIFI_STA);
  WiFi.begin(ssid, password);
  while (WiFi.status() != WL_CONNECTED) {    // 연결될 때까지 대기
    delay(500);
    Serial.print(".");
  }
  randomSeed(micros());
  Serial.println("");
  Serial.println("WiFi connected");
  Serial.println("IP address: ");
  Serial.println(WiFi.localIP());
}

// 구독 중인 토픽에 메시지가 오면 자동 호출 (파이썬 GPIO callback 과 같은 개념)
void callback(char* topic, byte* payload, unsigned int length) {
  Serial.print("Message arrived [");
  Serial.print(topic);
  Serial.print("] ");
  for (int i = 0; i < length; i++) {
    Serial.print((char)payload[i]);
  }
  Serial.println();
  if ((char)payload[0] == '1') {             // 메시지 첫 글자가 '1' 이면
    digitalWrite(BUILTIN_LED, LOW);          //   LED ON  (active LOW)
  } else {                                   // 그 외 ('0')
    digitalWrite(BUILTIN_LED, HIGH);         //   LED OFF
  }
}

void reconnect() {                           // MQTT server 에 (재)접속
  while (!client.connected()) {
    Serial.print("Attempting MQTT connection...");
    String clientId = "ESP8266Client-";
    clientId += String(random(0xffff), HEX);
    if (client.connect(clientId.c_str())) {
      Serial.println("connected");
      client.publish("outTopic", "hello world");
      client.subscribe("inTopic");           // inTopic 구독
    } else {
      Serial.print("failed, rc=");
      Serial.print(client.state());
      Serial.println(" try again in 5 seconds");
      delay(5000);
    }
  }
}

void setup() {
  pinMode(BUILTIN_LED, OUTPUT);
  Serial.begin(115200);
  setup_wifi();
  client.setServer(mqtt_server, 1883);       // broker 주소, 포트 1883
  client.setCallback(callback);              // 메시지 수신 시 callback 호출
}

void loop() {
  if (!client.connected()) {
    reconnect();
  }
  client.loop();                             // 수신 메시지 처리 (계속 불러줘야 함)

  unsigned long now = millis();              // 부팅 후 경과 ms
  if (now - lastMsg > 2000) {                // 2초마다
    lastMsg = now;
    ++value;
    snprintf(msg, MSG_BUFFER_SIZE, "hello world #%ld", value);
    Serial.print("Publish message: ");
    Serial.println(msg);
    client.publish("outTopic", msg);         // outTopic 에 게시
  }
}
