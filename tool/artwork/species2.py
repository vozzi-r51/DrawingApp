"""The 20-animal library: recipes + the teaching facts each page carries."""
import math
from animals import (Scene, mammal, bird, fish, turtle, ellipse, smooth_path,
                     capsule, taper)

# id: (en, ur, habitatEn, habitatUr, foodEn, foodUr, soundEn, soundUr)
FACTS = {
    'lion': ('Lion', 'شیر', 'Grasslands', 'گھاس کے میدان', 'Meat', 'گوشت', 'Roar', 'دہاڑ'),
    'tiger': ('Tiger', 'باگھ', 'Jungle', 'جنگل', 'Meat', 'گوشت', 'Growl', 'گرجنا'),
    'cat': ('Cat', 'بلی', 'Home', 'گھر', 'Fish', 'مچھلی', 'Meow', 'میاؤں'),
    'rabbit': ('Rabbit', 'خرگوش', 'Garden', 'باغ', 'Carrots', 'گاجر', 'Squeak', 'چوں چوں'),
    'giraffe': ('Giraffe', 'زرافہ', 'Savannah', 'کھلی زمین', 'Leaves', 'پتے', 'Hum', 'ہم ہم'),
    'panda': ('Panda', 'پانڈا', 'Bamboo forest', 'بانس کا جنگل', 'Bamboo', 'بانس', 'Squeak', 'چیں چیں'),
    'bear': ('Bear', 'ریچھ', 'Forest', 'جنگل', 'Honey', 'شہد', 'Growl', 'گرجنا'),
    'dog': ('Dog', 'کتا', 'Home', 'گھر', 'Bones', 'ہڈی', 'Woof', 'بھونک'),
    'deer': ('Deer', 'ہرن', 'Forest', 'جنگل', 'Grass', 'گھاس', 'Bleat', 'میمیاں'),
    'monkey': ('Monkey', 'بندر', 'Jungle', 'جنگل', 'Fruit', 'پھل', 'Chatter', 'چیں چیں'),
    'horse': ('Horse', 'گھوڑا', 'Farm', 'کھیت', 'Hay', 'بھوسا', 'Neigh', 'ہنہنانا'),
    'cow': ('Cow', 'گائے', 'Farm', 'کھیت', 'Grass', 'گھاس', 'Moo', 'میمیاں'),
    'sheep': ('Sheep', 'بھیڑ', 'Farm', 'کھیت', 'Grass', 'گھاس', 'Baa', 'بیاں'),
    'pig': ('Pig', 'سؤر', 'Farm', 'کھیت', 'Vegetables', 'سبزیاں', 'Oink', 'اُوں اُوں'),
    'frog': ('Frog', 'مینڈک', 'Pond', 'تالاب', 'Insects', 'کیڑے', 'Croak', 'ٹر ٹر'),
    'duck': ('Duck', 'بطخ', 'Pond', 'تالاب', 'Seeds', 'بیج', 'Quack', 'کواک'),
    'penguin': ('Penguin', 'پینگوئن', 'Ice', 'برف', 'Fish', 'مچھلی', 'Squawk', 'کیں کیں'),
    'owl': ('Owl', 'الو', 'Trees', 'درخت', 'Insects', 'کیڑے', 'Hoot', 'ہو ہو'),
    'fish': ('Fish', 'مچھلی', 'Sea', 'سمندر', 'Seaweed', 'سمندری گھاس', 'Blub', 'بلبل'),
    'turtle': ('Turtle', 'کچھوا', 'Sea shore', 'سمندر کا کنارہ', 'Seaweed', 'سمندری گھاس',
               'Splash', 'چھپاک'),
}

RECIPES = []

def recipe(sid, extra='flower'):
    def wrap(fn):
        RECIPES.append((sid, fn, extra))
        return fn
    return wrap


def scene(sid, extra, seed=None, sky='#DFF3FF', hills=('#CBE9A9', '#9BD770'), ground='#8ACB63'):
    sc = Scene(sid, sky=sky, hill_back=hills[0], hill_front=hills[1], ground=ground)
    sc.background(seed=seed_of(sid) if seed is None else seed, extra=extra)
    return sc


def seed_of(sid):
    for i, (s, _, _) in enumerate(RECIPES):
        if s == sid:
            return i
    return 0


@recipe('lion')
def lion():
    sc = scene('lion', 'flower')
    sc.spot_fill = '#C98B2B'
    mammal(sc, prefix='lion', body='#F5B24B', head='#F5B24B', ear='round', ear_size=18,
           ear_inner='#E7A03C', ear_fill='#F5B24B', mane='#D9822B', muzzle=(30, 22),
           nose='heart', tail='thin', tail_fill='#F5B24B', belly='#FFD9A0')
    return sc


@recipe('tiger', 'bush')
def tiger():
    sc = scene('tiger', 'bush')
    sc.spot_fill = '#3A2A2A'
    sc.stripe_fill = '#3A2A2A'
    mammal(sc, prefix='tiger', body='#F08A3C', head='#F08A3C', ear='round', ear_size=17,
           ear_inner='#F7C6A0', muzzle=(32, 22), nose='round', tail='thin',
           belly='#FFE0B8', body_spots=[(-0.55, -0.22, 10), (0.55, -0.22, 10), (0.0, -0.46, 9)],
           stripes=[(-0.36, -0.80, 11, 5, -12), (0.36, -0.80, 11, 5, 12),
                    (-0.90, 0.16, 9, 5, 78), (0.90, 0.16, 9, 5, -78)])
    return sc


@recipe('cat', 'flower')
def cat():
    sc = scene('cat', 'flower')
    mammal(sc, prefix='cat', body='#9AA7C7', head='#9AA7C7', ear='pointy', ear_size=20,
           ear_inner='#F3B7CD', muzzle=(26, 18), nose='heart', tail='thin', belly='#DCE3F2')
    return sc


@recipe('rabbit', 'butterfly')
def rabbit():
    sc = scene('rabbit', 'butterfly')
    mammal(sc, prefix='rabbit', body='#EDE6DA', head='#EDE6DA', ear='long', ear_size=36,
           ear_inner='#F3B7CD', muzzle=(22, 16), nose='heart', tail='puff', belly='#FFFDF7',
           head_rx=58, head_ry=54)
    return sc


@recipe('giraffe')
def giraffe():
    sc = scene('giraffe', 'flower')
    sc.spot_fill = '#C98B2B'
    mammal(sc, prefix='giraffe', body='#F2C14E', head='#F2C14E', ear='tiny', ear_size=24,
           horns='giraffe', head_cy=104, head_rx=52, head_ry=48, body_ry=54, neck=56,
           muzzle=(24, 16), nose='round', tail='thin', belly='#FFE7A8',
           body_spots=[(-0.55, -0.2, 10), (0.5, -0.3, 9), (0.1, 0.35, 11),
                       (-0.35, 0.45, 13), (0.62, 0.18, 11)],
           spots=[(-0.55, -0.55, 9), (0.5, -0.6, 8)])
    return sc


@recipe('panda', 'bush')
def panda():
    sc = scene('panda', 'bush')
    mammal(sc, prefix='panda', body='#FFFFFF', head='#FFFFFF', ear='round', ear_size=25,
           ear_inner='#3A2A2A', ear_fill='#3A2A2A', muzzle=(24, 18), nose='round',
           belly='#F2F2F2', tail='puff', tail_fill='#F2F2F2',
           spots=[(-0.44, -0.14, 17), (0.44, -0.14, 17)])
    return sc


@recipe('bear')
def bear():
    sc = scene('bear', 'bush')
    mammal(sc, prefix='bear', body='#B07B4F', head='#B07B4F', ear='round', ear_size=20,
           ear_inner='#D9A97A', muzzle=(28, 20), nose='round', tail='puff', belly='#E5C79E')
    return sc


@recipe('dog', 'flower')
def dog():
    sc = scene('dog', 'flower')
    sc.spot_fill = '#8B5E3B'
    mammal(sc, prefix='dog', body='#E0A96D', head='#E0A96D', ear='floppy', ear_size=22,
           ear_inner='#C98B5A', muzzle=(30, 20), nose='round', tail='bushy', belly='#F7DDBB',
           body_spots=[(-0.5, 0.1, 11)])
    return sc


@recipe('deer', 'butterfly')
def deer():
    sc = scene('deer', 'butterfly')
    sc.spot_fill = '#C98B5A'
    mammal(sc, prefix='deer', body='#D9A66B', head='#D9A66B', ear='tiny', ear_size=20,
           antlers='deer', muzzle=(24, 17), nose='round', tail='puff', belly='#F3DCBE',
           body_spots=[(-0.5, -0.1, 10), (0.45, 0.05, 10), (0.0, 0.42, 9), (0.62, -0.38, 9)])
    return sc


@recipe('monkey', 'bush')
def monkey():
    sc = scene('monkey', 'bush')
    mammal(sc, prefix='monkey', body='#A9744F', head='#A9744F', ear='round', ear_size=19,
           ear_inner='#F3C6A5', muzzle=(34, 26), nose='round', tail='curly', belly='#EBC9A0',
           head_ry=58)
    return sc


@recipe('horse')
def horse():
    sc = scene('horse', 'flower')
    mammal(sc, prefix='horse', body='#C08A5A', head='#C08A5A', ear='pointy', ear_size=16,
           mane='tuft', muzzle=(30, 20), nose='round', tail='bushy', tail_fill='#6B4A2F',
           belly='#E8C9A6', head_ry=60, head_rx=54)
    return sc


@recipe('cow', 'bush')
def cow():
    sc = scene('cow', 'bush')
    sc.spot_fill = '#3A2A2A'
    mammal(sc, prefix='cow', body='#FFFFFF', head='#FFFFFF', ear='floppy', ear_size=22,
           ear_inner='#F3B7CD', ear_fill='#FFE1E8', horns='cow', muzzle=(38, 24), nose='round',
           muzzle_fill='#FFE1E8', tail='thin',
           belly='#FFE6EC', body_spots=[(-0.5, -0.15, 13), (0.45, 0.2, 12), (0.05, -0.42, 10)])
    return sc


@recipe('sheep', 'flower')
def sheep():
    sc = scene('sheep', 'flower')
    mammal(sc, prefix='sheep', body='#F7F3EA', head='#4B4B55', ear='floppy', ear_size=20,
           ear_inner='#8A8A96', muzzle=(22, 16), nose='round', body_shape='wool',
           belly='#FFFFFF', tail='puff', tail_fill='#F7F3EA')
    return sc


@recipe('pig', 'bush')
def pig():
    sc = scene('pig', 'bush')
    mammal(sc, prefix='pig', body='#F7B6C2', head='#F7B6C2', ear='pointy', ear_size=18,
           ear_inner='#E88FA0', nose='pig', tail='curly', belly='#FFD9E0')
    return sc


@recipe('frog', 'flower')
def frog():
    sc = scene('frog', 'flower')
    mammal(sc, prefix='frog', body='#8FD16A', head='#8FD16A', ear='none', head_rx=80,
           head_ry=52, head_cy=196, body_rx=76, body_ry=46, body_cy=296, muzzle=None,
           nose=None, belly='#E4F5C9', tail=None, head_spaced=46, mouth_width=26)
    return sc


@recipe('duck', 'flower')
def duck():
    sc = scene('duck', 'flower')
    bird(sc, prefix='duck', body='#FFD166', belly='#FFF3D0', wing_fill='#F2B33D',
         beak='duck', feet='webbed', head_r=46)
    return sc


@recipe('penguin', 'bubbles')
def penguin():
    sc = scene('penguin', 'bubbles', sky='#CFE9F7', hills=('#E8F6FD', '#BFE3F2'),
               ground='#DCEFF8')
    bird(sc, prefix='penguin', body='#3A4A63', belly='#FFFFFF', wing_fill='#2C3A50',
         beak='short', beak_fill='#FFB24B', feet='webbed', head_r=44,
         face_patch='#FFFFFF')
    return sc


@recipe('owl', 'butterfly')
def owl():
    sc = scene('owl', 'butterfly')
    bird(sc, prefix='owl', body='#A9744F', belly='#F3DCBE', wing_fill='#8A5A3B',
         beak='owl', beak_fill='#FFB24B', feet='none', tuft='owl', head_r=52,
         eye_spaced=27, eye_scale=1.5)
    return sc


@recipe('fish', 'bubbles')
def fish_page():
    sc = scene('fish', 'bubbles', sky='#A8E1F5', hills=('#8FD3EF', '#F2DFA8'),
               ground='#EFD79B')
    fish(sc, prefix='fish', body='#FF9F1C', fin_fill='#FFC15E')
    return sc


@recipe('turtle', 'bubbles')
def turtle_page():
    sc = scene('turtle', 'bubbles', sky='#BFE7FF', hills=('#CBE9A9', '#9BD770'))
    turtle(sc, prefix='turtle', shell='#7FB069', skin='#A8D5A2')
    return sc


def all_species():
    return [(sid, fn(), extra) for sid, fn, extra in RECIPES]
