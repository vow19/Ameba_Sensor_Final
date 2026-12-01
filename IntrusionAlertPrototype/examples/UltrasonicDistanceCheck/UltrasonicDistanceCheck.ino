// Ameba AMB82-mini：老師 11/26 課堂接法，僅測距，不需要 Wi-Fi 或攝影機。
// VCC -> VDD33、GND -> GND、Trig -> 2、Echo -> 1。
// 3.3V 能否穩定工作取決於模組版本，須實測；若改 5V，Echo 須另做電位轉換。
const int TRIG_PIN = 2;
const int ECHO_PIN = 1;
unsigned long sequence = 0;

void setup() {
    Serial.begin(115200);
    pinMode(TRIG_PIN, OUTPUT);
    digitalWrite(TRIG_PIN, LOW);
    pinMode(ECHO_PIN, INPUT);
    delay(1000);
    Serial.println("ULTRASONIC_DISTANCE_CHECK_V1");
    Serial.println("DIST_HEADER,uptime_ms,sequence,echo_us,distance_cm,status");
}

void loop() {
    digitalWrite(TRIG_PIN, LOW);
    delayMicroseconds(2);
    digitalWrite(TRIG_PIN, HIGH);
    delayMicroseconds(10);
    digitalWrite(TRIG_PIN, LOW);
    unsigned long echoUs = pulseIn(ECHO_PIN, HIGH, 30000);
    float cm = echoUs * 0.0343f / 2.0f;
    bool valid = echoUs != 0 && cm >= 2.0f && cm <= 400.0f;
    Serial.print("DIST,"); Serial.print(millis());
    Serial.print(','); Serial.print(++sequence);
    Serial.print(','); Serial.print(echoUs);
    Serial.print(','); if (valid) Serial.print(cm, 1);
    Serial.print(','); Serial.println(!echoUs ? "NO_ECHO" : valid ? "OK" : "OUT_OF_RANGE");
    delay(250); // 每次測完至少間隔 250ms；避免連續觸發。
}
