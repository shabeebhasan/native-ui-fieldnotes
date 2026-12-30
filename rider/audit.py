"""Run with Python 3, Pillow and ffmpeg. No app resources are overwritten."""
from pathlib import Path
from PIL import Image, ImageChops, ImageStat
import json, subprocess, argparse
ROOT = Path(__file__).resolve().parent

def pack(dest):
    if dest:
        dest.mkdir(parents=True, exist_ok=False)
    before = after = 0
    frames = {}
    for name in ('sky','town','street','rider','scarf','shadow','wheel'):
        source = Image.open(ROOT/'art'/f'{name}.png').convert('RGBA')
        x,y,r,b = source.getchannel('A').getbbox()
        # Keep one logical unit of padding, at 3 pixels per unit.
        x,y = max(0,x//3-1)*3, max(0,y//3-1)*3
        r,b = min(source.width,((r+2)//3+1)*3), min(source.height,((b+2)//3+1)*3)
        tile = source.crop((x,y,r,b))
        rebuilt = Image.new('RGBA', source.size)
        rebuilt.paste(tile,(x,y))
        assert rebuilt.tobytes() == source.tobytes(), name
        before += source.width*source.height*4
        after += tile.width*tile.height*4
        frames[name] = [x//3,y//3,tile.width//3,tile.height//3]
        if dest:
            tile.save(dest/f'{name}.png')
    if dest:
        (dest/'frames.json').write_text(json.dumps(frames,indent=2)+'\n')
    print('Frames [x,y,width,height] in logical units:',frames)
    print('RGBA bytes:',before,after,'reduction %.2f%%' % (100*(1-after/before)))

def motion(n):
    # Same 540px-wide exports. Omit header and progress indicator.
    size = (540,320)
    raw = subprocess.check_output(['ffmpeg','-v','error','-i',str(ROOT.parent/'media'/f'{n}.mp4'),
        '-vf','crop=540:320:0:220,format=gray','-frames:v','150','-f','rawvideo','-'])
    stride = size[0]*size[1]
    assert len(raw)==stride*150
    diffs = []
    for off in range(0,len(raw),stride):
        frame = Image.frombytes('L',size,raw[off:off+stride])
        if off:
            diffs.append(ImageStat.Stat(ImageChops.difference(prev,frame)).mean[0])
        prev = frame
    print(n,'low-change pairs / 149 at thresholds 0.5, 1, 2:',
          [sum(v < threshold for v in diffs) for threshold in (.5,1,2)])

if __name__=='__main__':
    cli=argparse.ArgumentParser()
    cli.add_argument('--export',type=Path,help='New output directory for trimmed sprites and frame offsets')
    pack(cli.parse_args().export)
    for study in range(18,22):
        motion(study)
