import re
APP = 'com.driftsys.dashscene.showcase'
def hist(line): return {int(a): int(b) for a, b in re.findall(r'(\d+)ms=(\d+)', line)}
def touched(t):
    for l in t.split('\n'):
        if 'swipe-up (server) is stealing touch' in l or ('ActivityTaskManager: START ' in l and APP not in l and 'android.intent.category.HOME' not in l):
            return 'the phone was touched: ' + l.strip()[:160]
SHADER = re.compile(r'(shader|pipeline|variant).*(error|fail|not supported|missing|invalid)|(error|fail\w*).*(shader|pipeline|variant)|InternalError|VK_ERROR|Local keyword', re.I)
def shader_errors(t):
    """Lines of the player's process that report a shader, variant or pipeline failure."""
    m = re.search(r'^ *[\d.]+ +(\d+) +\d+ \w Unity +: \[showcase\] renderer: ', t, re.M)
    if not m: return ['no player process in the log']
    return [l for l in t.split('\n') if re.match(rf' *[\d.]+ +{m[1]} ', l) and SHADER.search(l) and '[dashscene]' not in l]
def player_errors(t):
    """Lines of the player's process at error level from Unity, or that name an exception. Added for this session."""
    m = re.search(r'^ *[\d.]+ +(\d+) +\d+ \w Unity +: \[showcase\] renderer: ', t, re.M)
    if not m: return ['no player process in the log']
    return [l for l in t.split('\n') if re.match(rf' *[\d.]+ +{m[1]} ', l) and (re.search(r' [EF] Unity +: ', l) or re.search(r'\w*Exception\b', l))]
