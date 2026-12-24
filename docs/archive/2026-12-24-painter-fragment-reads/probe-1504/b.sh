L=$(cd "$(dirname "$0")" && pwd); export APK=$L/apks/unity-probe-1504-b.apk ARMS="a b c k r f e d h canvas none"
SHOTS=shots-b python3 $L/drive.py shots && python3 $L/drive.py round 3 fwd S1,RR1,G1,A6,surfaces,typography,layout a,c,k,e,d,h,canvas,none && python3 $L/drive.py round 4 back S1,RR1,G1,A6,surfaces,typography,layout a,c,k,e,d,h,canvas,none
