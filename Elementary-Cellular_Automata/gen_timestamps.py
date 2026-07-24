def break_into_minutes_and_seconds(seconds):
    return seconds // 60, seconds % 60

max_anims = 256
anim_length = 3.5
total_length = anim_length * max_anims

with open("timestamps.txt", 'w') as f:
    prev = 0
    counter = 0
    for i in range(1, max_anims + 1):
        curr = i * anim_length
        prev_mins, prev_secs = break_into_minutes_and_seconds(prev)
        curr_mins, curr_secs = break_into_minutes_and_seconds(curr)
        
        print('Rule %d) 00:%02d:%02d' % (counter, prev_mins, prev_secs), end='', file=f)
        print(' - ', end='', file=f)
        print('00:%02d:%02d' % (curr_mins, curr_secs), file=f)
        prev = curr
        curr += anim_length
        counter += 1
