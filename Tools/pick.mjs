// node Tools/pick.mjs <goals.txt> [expected.txt]   which built-in kit the app picks for each typed goal: word list plus typo handling, no AI.
// Kit "*" = place, event or money kit, which an object beats. Word "~" = weak, "!" = as strong as an object.
import {readFileSync} from 'node:fs';
const LIST=`phone: phone, iphone, nokia, mobile, smartphone, oneplus, samsung galaxy, ~galaxy, ~samsung, pixel, redmi, realme, vivo, oppo, nothing phone, motorola, moto, poco, iqoo, z fold, z flip, fold 7, flip 7, s24, s25, s26, s25 ultra, s26 ultra, infinix, xiaomi, phone screen, screen replacement, ~recharge, screen guard, tempered glass
tablet: tablet, ipad, ~tab, apple pencil, galaxy tab, xiaomi pad
laptop: laptop, macbook, mac mini, imac, ~mac, thinkpad, chromebook, ~dell, ~hp, ~lenovo, ~asus, ~acer, zenbook, vivobook, ideapad, xps
gaming laptop: gaming laptop, ~rog, legion, omen, ~tuf, alienware, victus, loq, nitro, zephyrus, helios
gaming PC: pc, gaming pc, pc build, ~computer, ~desktop, cpu, processor, ~ram, motherboard, ~setup, gaming setup, ryzen, ssd, hard disk, pc parts
graphics card: graphics card, gpu, rtx, radeon, geforce, 4060, 4070, 5060, 5070, 5080, 5090
monitor: monitor, ultrawide, 144hz, 240hz, benq
computer keyboard: mechanical keyboard, keyboard, keychron, keycaps, keeb, wooting
mouse: mouse, mousepad, razer, ~logitech, superlight
headphones: headphone, ~bose, airpods max, sennheiser, xm4, xm5, xm6, audio technica, beyerdynamic, dac, ~sony
earbuds: earbuds, airdopes, earphones, airpod, buds, tws, iem, neckband
speaker: speaker, jbl, boombox, soundbar, home theatre, ~marshall, alexa, homepod, subwoofer, woofer, sonos
smartwatch: smartwatch, smart watch, apple watch, watch ultra, garmin, fitbit, fitness band, whoop, galaxy watch, amazfit
camera: camera, dslr, mirrorless, canon, nikon, fujifilm, fuji, instax, polaroid, leica, ricoh, sony a7, a7iv, a6700, zv e10, tripod, gimbal, photography
camera lens: camera lens, ~lens, 50mm, 85mm, 35mm, prime lens, zoom lens, macro lens, telephoto, tamron
action camera: gopro, go pro, action camera, insta360, osmo, ~vlog, vlogging
drone: drone, dji, mavic
printer: printer, 3d printer, 3d printing, bambu, bambu lab
e-reader: kindle, e reader, ereader, kobo
PS5: ps5, ps5 pro, playstation, ps4, ps6, ~console, gaming console, ps plus
Xbox: xbox, game pass
handheld console: nintendo, ~switch, switch 2, steam deck, rog ally, handheld, legion go
VR headset: vr, vr headset, quest 3, meta quest, vision pro
rifle skin: valorant skin, valo skin, valorant, valo, vandal, phantom vandal, phantom skin, operator skin, skins, ~skin, gun skin, weapon skin, reaver, elderflame, kuronami, cs2, csgo, cs go, counter strike, cs2 skin, ak 47, ak47, awp, m416, cod, call of duty, codm, warzone, overwatch, apex legends, rainbow six, ~gun, airsoft, nerf
knife skin: knife skin, karambit, butterfly knife, melee skin, valorant knife, cs2 knife, bayonet, ~knife
game coins: uc, bgmi uc, pubg uc, valorant points, vp, radianite, cp, cod points, free fire diamonds, ff diamonds, mlbb diamonds, ~diamonds, robux, roblox, v bucks, vbucks, ~gems, primogems, genesis crystals, riot points, fc points, fifa points, fut coins, steam wallet, steam gift card, google play card, google play gift card, redeem code, top up, topup, in game currency, game currency, game money, ~coins
loot drop: bgmi, pubg, pubg skin, bgmi skin, free fire, freefire, free fire skin, fortnite, battle royale, loot, loot box, airdrop, crate
hero sword: sword, katana, genshin, genshin impact, honkai, star rail, wuthering waves, zenless zone zero, gacha, league of legends, lol skin, dota, dota 2, mobile legends, mlbb, clash of clans, clash royale, brawl stars, hero skin, rpg, zelda, skyrim
pixel pickaxe: minecraft, minecraft account, minecraft java, minecraft server, pickaxe, terraria, stardew valley
controller: controller, ps5 controller, ps4 controller, xbox controller, game controller, gamepad, dualsense, dualshock, 8bitdo, joystick
video game: video game, ~game, ~games, pc game, ps5 game, steam, steam game, steam sale, epic games, ~gta, ~gta 6, ~gta 5, ~gta vi, ea fc, fc 26, fc 27, fifa, cyberpunk, red dead, rdr2, god of war, elden ring, spiderman game, forza, assassins creed, hogwarts legacy, black myth wukong, wwe 2k, nba 2k, ubisoft, game key
gaming chair: gaming chair, racing chair, secretlab, green soul
racing rig: racing wheel, sim racing, sim rig, logitech g29, g29, g923, g920, moza, racing setup, gaming wheel, f1 wheel
arcade machine: arcade, arcade machine, pinball, gaming zone, gaming cafe, timezone, smaaash
retro handheld: gameboy, game boy, anbernic, miyoo, miyoo mini, retro console, retro handheld, emulator, psp, tamagotchi
trading cards: pokemon, pokemon cards, trading cards, tcg, yugioh, booster pack, booster box, football cards, cricket cards
stream setup: webcam, stream, streaming, streaming setup, stream setup, twitch, stream deck, elgato, youtube setup, capture card, content creation, ring light
gaming headset: gaming headset, headset, hyperx, steelseries, razer headset, astro a50, headphones with mic, headphone with mic
battle pass: battle pass, royale pass, royal pass, elite pass, season pass, starlight, rank push, rank boost, immortal, ~rank
calculator: calculator, scientific calculator, casio calculator, fx 991, fx991
water bottle: bottle, water bottle, stanley, stanley cup, tumbler, sipper, owala, hydro flask, flask, thermos, milton
kettle: kettle, electric kettle, maggi maker, egg boiler
t-shirt: t shirt, tshirt, tee, tees, oversized tshirt, graphic tee, polo tshirt, polo shirt
jersey: jersey, football jersey, cricket jersey, rcb jersey, csk jersey, india jersey, basketball jersey
jeans: jeans, baggy jeans, cargo, cargo pants, trousers, pants, levis, palazzo
cap: cap, hat, new era, snapback, topi, bucket hat
clogs: crocs, clogs
pizza: pizza, dominos, ~food, eating out, burger, biryani, momos, shawarma, buffet, foodie, pizza party, ~treat, mcdonalds, kfc, ~canteen
bubble tea: bubble tea, boba, iced coffee, cold coffee, starbucks, matcha, milkshake, cafe hopping
teddy bear: teddy, teddy bear, soft toy, plushie, plush, stuffed toy, labubu, squishmallow, jellycat
anime figure: anime, anime figure, action figure, figurine, figure, funko, funko pop, gundam, nendoroid, gojo, luffy, naruto
toy bricks: lego, lego set, technic, building blocks, mechanix
puzzle cube: rubiks, rubiks cube, ~cube, speed cube, gan cube, puzzle
record player: turntable, record player, vinyl, vinyls
bouquet: bouquet, flowers, flower, roses, ~rose, tulips, rose day, date night, ~date
bean bag: bean bag, beanbag
drawing tablet: drawing tablet, wacom, wacom tablet, huion, huion tablet, xp pen, pen tablet, graphics tablet, pen display
subscription: subscription, spotify, youtube premium, apple music, discord nitro, chatgpt, chatgpt plus, claude pro, hotstar, jiohotstar, prime video, crunchyroll, canva, icloud
photo wall: room decor, photo wall, hostel decor, hostel room, hostel stuff, dorm, dorm decor, fairy lights, polaroids, poster, wall art, tapestry, led strip, ~aesthetic room, curtains
TV: tv, television, oled, smart tv, bravia, netflix
projector: projector
power bank: power bank, powerbank, charger, extension board, inverter, generator, solar, ups
wifi router: wifi, router, broadband, ~internet
street motorbike: ktm, duke, ~bike, motorbike, motorcycle, ~honda, honda shine, mt15, mt 15, ~yamaha, apache, pulsar, dominar, splendor, gixxer, hornet, raider, ns200, ns 200, xpulse, fz, ronin, g310
sports bike: sports bike, superbike, r15, ninja, kawasaki, rs457, rs 457, aprilia, rc 390, rc390, r3, r1, zx4r, zx10r, hayabusa, busa, ducati, karizma, panigale, cbr
classic motorbike: royal enfield, enfield, bullet, classic 350, hunter 350, himalayan, meteor 350, interceptor, continental gt, gt 650, jawa, yezdi, triumph, speed 400, scrambler, harley, cb350, rx100, rx 100, rajdoot
scooter: scooter, scooty, activa, vespa, ~ola, ola s1, ather, jupiter, access 125, ntorq, chetak, dio, iqube, rizta, burgman, aerox, electric scooter, moped, ~petrol, ~fuel
bicycle: cycle, bicycle, mtb, cycling, road bike, gravel bike, fixie, btwin
hatchback car: ~car, first car, new car, swift, baleno, i20, i10, alto, wagonr, wagon r, tiago, altroz, ~gaadi, polo, sedan, honda city, verna, virtus, slavia, civic, dzire, bmw, audi, mercedes, tesla, second hand car, family car, kwid, glanza, ignis, celerio
sports car: sports car, supercar, porsche, mustang, ferrari, lamborghini, lambo, mclaren, bugatti, supra, corvette, aston martin
SUV: suv, thar, creta, nexon, scorpio, xuv, xuv700, fortuner, brezza, seltos, harrier, jeep, jimny, defender, bolero, innova, tata punch, sonet, hector, exter, fronx, ertiga, carens, 3xo, magnite, taigun, kushaq, hyryder, grand vitara, roxx, range rover, land cruiser, endeavour, curvv
helmet: helmet, axor, ls2, agv
riding jacket: riding jacket, riding gear, riding gloves, riding boots, rynox, panniers, saddle bags
toolbox: ~repair, ~service, servicing, tools, ~modification, ~mods, exhaust, tyre, alloys, bike repair, car repair, bike modification
steering wheel: driving, licence, license, driving school, driving classes
sofa: sofa, couch, recliner, furniture, ikea
bed: bed, mattress, gadda, bedsheet, blanket, pillow
study desk: desk, ~table, study table, standing desk, desk setup, wfh setup
office chair: chair, office chair, ergonomic chair, herman miller
wardrobe: almirah, cupboard, almari, ~wardrobe
dining table: dining, dining table
lamp: lamp, ~lights, lighting, ~led, chandelier, neon sign, neon light
fridge: fridge, refrigerator, freezer
washing machine: washing machine, washer, dishwasher
AC: ac, inverter ac, air conditioner, split ac
fan: ~fan, cooler, ceiling fan, table fan, air cooler
microwave: microwave, oven, otg, induction, chimney, stove, toaster
mixer grinder: mixer, ~grinder, mixer grinder, juicer, blender, cookware, pressure cooker, crockery, bartan
coffee machine: ~coffee, coffee machine, coffee maker, coffee grinder, espresso, nespresso, aeropress, moka pot, french press, delonghi
air fryer: air fryer, airfryer
vacuum cleaner: vacuum, vacuum cleaner, roomba, robot vacuum
water purifier: purifier, ro, aquaguard
geyser: geyser, heater
pot plant: plant, garden, gardening, bonsai, monstera
house: ~house, ~home, flat, ~ghar, makaan, plot, zameen, home loan, apartment, land, 2bhk, 1bhk, 3bhk, villa, farmhouse, chhat, new house, apna ghar, construction, borewell
keys: rent, deposit, ~pg, hostel, move out, moving out, shifting, brokerage, packers and movers, relocation
paint roller: renovation, ~paint, ghar ka paint, interior, room makeover, ~decor, makeover, home decor, wallpaper, bathroom, modular kitchen
sneakers: sneaker, shoe, jordan, nike, adidas, puma, new balance, yeezy, converse, air force, air max, dunk, samba, asics, ~vans, kicks, onitsuka, hoka, salomon, skechers, running shoes, gym shoes, joote, joota, sports shoes, basketball shoes, badminton shoes
boots: boots, timberland, doc martens, dr martens, chelsea boots, trekking shoes, hiking shoes
formal shoes: formal shoes, loafer, dress shoes
heels: heel, stiletto, sandal, wedges, louboutin, jimmy choo, ballet flats
wristwatch: watch, rolex, titan, casio, g shock, gshock, seiko, tissot, fossil, omega, ghadi, hmt, tag heuer, daniel wellington, moonswatch, tudor, cartier, longines
sunglasses: sunglasses, ray ban, rayban, goggles, oakley, wayfarer, aviators
handbag: handbag, ~bag, purse, michael kors, gucci, louis vuitton, lv, tote, birkin, hidesign, kate spade, sling bag, prada, coach bag, ysl, dior bag, chanel bag, ~coach
backpack: backpack, rucksack, school bag, laptop bag, office bag, wildcraft
jacket: jacket, denim jacket, ~clothes, ~shopping, ~kapde, zara, uniqlo, wardrobe upgrade, new wardrobe, myntra, h m, ajio, meesho, snitch
hoodie: hoodie, sweatshirt, tracksuit, fleece, tech fleece
suit: suit, blazer, tuxedo, formals, tie, necktie, bow tie, waistcoat
kurta: kurta, kurti, pathani, salwar, chikankari, ethnic wear
lehenga: lehenga, lehnga, gown, anarkali, ~outfit, sabyasachi, sharara, chaniya choli, wedding dress, wedding outfit, farewell dress
saree: saree, sari, kanjivaram, banarasi, paithani, ~silk
shirt: shirt, formal shirt, check shirt, flannel, linen shirt, cuban shirt, hawaiian shirt, denim shirt, uniform, co ord, coord
dress: dress, frock, sundress, maxi dress, bodycon, party dress, black dress, prom dress, one piece dress, party wear
shorts: shorts, gym shorts, swim shorts, boxer shorts, jorts, boxers
track pants: track pants, trackpants, joggers, sweatpants, lowers, pyjama, pajama, leggings, yoga pants, gym clothes, gym wear, night suit, nightwear
sweater: sweater, cardigan, pullover, jumper, woollen, woolen, knitwear, thermals, thermal wear
puffer jacket: puffer, puffer jacket, down jacket, winter jacket, winter clothes, winter wear, north face, parka
leather jacket: leather jacket, biker jacket
varsity jacket: varsity, varsity jacket, bomber jacket, letterman, college jacket, bomber
coat: coat, trench coat, overcoat, raincoat
beanie: beanie, woollen cap, winter cap, ~gloves, mittens
scarf: scarf, muffler, ~stole, shawl, dupatta, pashmina, scarves, bandana
socks: socks, tights, stockings
belt: belt
slides: slides, sliders, sandals, birkenstock, floaters
flip-flops: flip flops, flip flop, chappal, slippers
skirt: skirt
top: crop top, tank top, tube top, corset, tops, ~top, crochet top, sports bra
sherwani: sherwani, bandhgala, manyavar, achkan, nehru jacket
juttis: jutti, mojari, kolhapuri
football boots: football boots, football studs, football shoes, cleats, turf shoes
dungarees: dungaree, overalls, jumpsuit, romper
wallet: wallet, card holder, cardholder
ring: ring, engagement ring, ~diamond, solitaire, proposal, propose, moissanite, angoothi, ~platinum
necklace: necklace, ~chain, gold chain, silver chain, mangalsutra, jewellery, jewelry, pendant, locket, bracelet, bangle, kangan, payal, anklet, kada, tanishq, pandora
earrings: earring, jhumka, jhumke, piercing, nose pin, nose ring, diamond studs, studs
perfume: perfume, attar, sauvage, ~chanel, ~dior, fragrance, cologne, creed, oud, deo, deodorant
hair dryer: hair dryer, airwrap, dyson, straightener, ~hair, haircut, hair transplant, keratin, ~salon, smoothening, hair colour, hair color
trimmer: trimmer, shaver, grooming, beard
make-up: makeup, make up, skincare, skin care, lipstick, cosmetics, facial, laser, nykaa, sephora, dermatologist, nails, nail art, botox, parlour, sunscreen, ~mirror
tattoo machine: tattoo
glasses: glasses, specs, spectacles, chashma, lenskart, lasik, contact lens, contact lenses, eye surgery
piggy bank*: ~savings, ~saving, emergency, emergency fund, emergency money, bachat, rainy day, backup fund, ~backup, 1 lakh, first lakh, one lakh, 2 lakh, 5 lakh, 10 lakh, ~lakh, gullak, safety net, retirement, just saving, ~kuch, ~idk, ~future, ~random, ~money, ~fund, layoff, notice period, career break, quit job, ~job
savings jar*: jar, no zomato, no swiggy, no spend, sutta, smoking, cigarette, daaru, 52 week challenge, 52 weeks, ~challenge, chillar, loose change, vape
graduation cap*: ~college, ~fees, college fees, school fees, ~sem, masters, ms in, mba, degree, university, tuition, semester, btech, study abroad, education, admission, phd, blocked account, iit, iim, isb, mbbs, exchange program, edu loan, education loan, ~studies, padhai, convocation, graduation
books: book, ~course, udemy, coaching, ~classes, ~class, bootcamp, certification, upsc coaching, manga, novel, comics, online course, coursera, ~language, cfa, ca final, ca inter
exam paper: exam, ielts, toefl, gre, gmat, cat exam, upsc, ~gate, neet, jee, test series, ssc, clat, cuet
trophy*: trophy, competition, tournament, hackathon, championship, medal, prize
wedding stage*: wedding, shaadi, shadi, marriage, sangeet, mehndi, haldi, bachelor party, bachelorette, engagement, roka, reception, ~didi, pre wedding
gift box*: ~gift, ~surprise, anniversary, valentine, rakhi, ~reward, something nice, ~something, mothers day, fathers day, secret santa, raksha bandhan, ~gf, ~bf, ~girlfriend, ~boyfriend, ~wife, ~husband, ~bestie, ~bhai, ~behen, ~brother, ~sister, ~myself, ~secret, gift card
birthday cake*: birthday, bday, ~party, cake, 18th, 21st
diya*: diwali, eid, holi, puja, pooja, navratri, christmas, onam, ganpati, pujo, ramzan, pongal, lohri, chhath, karwa chauth, crackers, garba, dandiya, ~festival, new year
first-aid box: medical, hospital, surgery, ~health, doctor, therapy, therapist, operation, ~treatment, mri, checkup, check up, physio, physiotherapy, counselling, medicine, dawai, ilaj, ilaaj, ivf, implant, hearing aid, wheelchair, egg freezing
tooth with braces: braces, invisalign, aligner, teeth, tooth, dental, dentist, root canal, retainer, teeth whitening
umbrella: insurance, term plan, lic, ~premium, policy
heart*: donation, charity, ngo, donate, ~parents, ~mom, ~mum, ~dad, ~mummy, ~papa, ~maa, ~amma, ~appa, ~dadi, ~nani, orphanage, daan
pram: ~baby, baby shower, pram, stroller, ~delivery, newborn, ~kid
gold bar*: gold, sona, gold coin, silver, digital gold, sgb, dhanteras
rocket*: business, startup, side hustle, website, youtube channel, clothing brand, reselling, dropshipping, domain, developer account, agency, ~brand
shop*: shop, cafe, stall, tea stall, chai, tapri, restaurant, thrift store, ~store, food truck, cloud kitchen, bakery, dukaan, franchise
money plant*: investment, sip, mutual fund, stocks, ~invest, crypto, fd, ipo, bitcoin, shares, trading, ppf, nps, !fixed deposit, !recurring deposit, index fund, nifty, ethereum, demat, zerodha, groww, f o
paid-off bill*: loan, emi, debt, udhaar, udhar, karz, ~bill, wapas, lautana, pay back, payback, ~dues, challan, ~tax, income tax, electricity bill, bijli, owe, lazypay, paise dene
credit card*: credit card, card bill, cc bill, ~card
beach*: goa, beach, maldives, bali, andaman, thailand, phuket, krabi, gokarna, varkala, kerala, sri lanka, pondicherry, pondy, lakshadweep, mauritius, surfing, alibaug, vizag, island, cruise, santorini, greece
scuba mask*: scuba, scuba diving, snorkelling, snorkeling, freediving, diving, swimming, !swimming goggles
mountains*: manali, ladakh, leh, himachal, shimla, kashmir, spiti, trek, trekking, mountain, hills, rishikesh, uttarakhand, switzerland, nepal, everest, sikkim, meghalaya, kasol, mcleodganj, dharamshala, mussoorie, nainital, darjeeling, gangtok, tawang, munnar, ooty, coorg, lonavala, gulmarg, zanskar, bhutan, arunachal, north east, northeast, himalaya, pahad, chopta, jibhi, skiing, snow, hill station
paraglider*: paragliding, paraglide, bir billing, skydiving, skydive, bungee, hang gliding, zipline, hot air balloon, ~adventure
plane*: flight, plane, dubai, singapore, europe, london, usa, vietnam, international trip, foreign trip, korea, italy, spain, turkey, georgia, baku, new york, nyc, america, canada, australia, new zealand, germany, iceland, northern lights, amsterdam, uk, malaysia, hong kong, china, egypt, kenya, south africa, abroad, seoul, disneyland, schengen, bangkok, pilot training, flying
train*: train, irctc, ghar jane, ghar jaana, hometown, vande bharat, going home, metro pass
bus*: bus, bus pass, sleeper bus
suitcase*: ~trip, ~travel, ~vacation, ~holiday, luggage, suitcase, trolley, honeymoon, ~tour, solo trip, getaway, staycation, resort, hotel, airbnb, ~break, sabbatical, gap year, jaipur, udaipur, rajasthan, jaisalmer, kutch, hampi, mumbai, ~delhi, ~reunion, ~college trip, graduation trip
camper van*: road trip, roadtrip, caravan, camper van, campervan
temple*: temple, vaishno devi, kedarnath, char dham, tirupati, varanasi, banaras, kashi, mandir, yatra, amarnath, shirdi, rameshwaram, badrinath, somnath, dwarka, vrindavan, mathura, ayodhya, ujjain, mahakal, pilgrimage, sabarimala, darshan, kumbh
Taj Mahal*: taj mahal, taj, agra
Paris tower*: paris, france, eiffel, eiffel tower
torii gate*: japan, tokyo, kyoto, osaka, !mount fuji, !mt fuji
mosque*: mosque, masjid, umrah, hajj, makkah, mecca, madina, dargah, ajmer
gurdwara*: gurdwara, gurudwara, golden temple, amritsar, hemkund
church*: church, velankanni
passport*: passport, visa, immigration, green card
tent*: camping, tent, sleeping bag, decathlon
concert ticket*: concert, coldplay, ~ticket, sunburn, ~movie, ipl, lollapalooza, comic con, f1, grand prix, taylor swift, arijit, ed sheeran, bts, diljit, music festival, fan pit, match ticket, ~match, world cup, ~passes, ~pass, ap dhillon, karan aujla, travis scott, imax, tomorrowland
guitar: guitar, ukulele, violin, sitar, flute, saxophone, veena
electric guitar: electric guitar, stratocaster, telecaster, les paul, gibson, ibanez, epiphone, squier, fender, bass guitar, ~bass, guitar amp
piano: piano, synth, synthesizer, harmonium, casio keyboard, yamaha keyboard, midi, music keyboard
drum kit: drum, tabla, cajon, dhol, dholak, mridangam, handpan, percussion
cricket bat: cricket, ~bat, cricket bat, cricket kit, english willow, kashmir willow
football: football, soccer, ~turf, basketball, volleyball, hockey, ~sports
badminton racket: badminton, racket, racquet, tennis, yonex, pickleball, squash, padel, table tennis
dumbbells: gym, protein, whey, dumbbell, ~weights, ~trainer, personal trainer, creatine, fitness, cult, cultfit, home gym, supplements, boxing, mma, crossfit, kettlebell, weight loss, nutritionist
treadmill: treadmill, ~running, marathon, walking pad, ironman, hyrox, exercise bike
yoga mat: yoga, pilates, zumba, meditation, vipassana, ~retreat
skateboard: skateboard, skates, longboard, hoverboard, rollerblades, surfboard
board game: board game, carrom, catan, poker, dnd, uno cards, snooker, pool table, pool cue
chess set: chess, chess set, chessboard, fide
toy car: hot wheels, diecast, rc car, toy, scale model
telescope: telescope, astronomy, binoculars, dobsonian, celestron, stargazing, microscope
easel: painting, canvas, sketch, ~craft, ~art, calligraphy, copic, drawing
pottery wheel: pottery, clay, ceramics
fountain pen: pen, fountain pen, lamy, parker, montblanc, stationery, ~journal, ~ink
sewing machine: sewing, silai, stitching, tailoring, crochet, knitting, embroidery, yarn
microphone: mic, microphone, podcast, recording, singing, shure, audio interface, home studio, studio time, music video
DJ deck: dj, ddj, dj controller, dj deck, pioneer dj, serato
dance bells: dance, arangetram, bharatanatyam, kathak, ghungroo, salsa, odissi
costume mask: cosplay, costume, halloween, fancy dress, lightsaber
puppy: puppy, pup, dog, labrador, golden retriever, husky, beagle, ~pet, kutta, vet, pug, shih tzu, pomeranian, german shepherd, corgi, neuter, rabbit, hamster, parrot
kitten: kitten, persian cat, billi, cat, maine coon
fish tank: ~fish, fish tank, aquarium, planted tank, ~tank, betta, aquascape, turtle`;
const STOP=new Set('insta project place money month after first friend friends sister brother something saving savings paise karna chahiye apna mera naya white black'.split(' '));
export const KITS=LIST.split('\n').map(l=>{const i=l.indexOf(': '),star=l[i-1]==='*';return {kit:l.slice(0,star?i-1:i),words:l.slice(i+2).split(', ').map(w=>w[0]==='~'?[w.slice(1),star?0:10]:w[0]==='!'?[w.slice(1),100]:[w,star?50:100])};});
const KNOWN=new Set(KITS.flatMap(k=>k.words.map(w=>w[0])));
function edits(a,b){const d=[...Array(a.length+1)].map((_,i)=>[i]);for(let j=0;j<=b.length;j++)d[0][j]=j;
  for(let i=1;i<=a.length;i++)for(let j=1;j<=b.length;j++){d[i][j]=Math.min(d[i-1][j]+1,d[i][j-1]+1,d[i-1][j-1]+(a[i-1]!==b[j-1]));if(i>1&&j>1&&a[i-1]===b[j-2]&&a[i-2]===b[j-1])d[i][j]=Math.min(d[i][j],d[i-2][j-2]+1);}
  return d[a.length][b.length];}
export function pick(text){
  const clean=text.toLowerCase().replace(/['’]/g,'').replace(/[^a-z0-9]+/g,' ').trim(),t=' '+clean+' ',loose=clean.split(' ').filter(x=>x.length>4&&!KNOWN.has(x)&&!KNOWN.has(x.replace(/s$/,''))&&!STOP.has(x));
  let best={score:0,kit:null,word:''};
  for(const {kit,words} of KITS)for(const [w,s] of words){let score=0;
    if(t.includes(' '+w+' ')||t.includes(' '+w+'s '))score=s+w.length;
    else if(w.length>4&&!w.includes(' '))for(const x of loose){if(x[0]===w[0]&&Math.min(edits(x,w),edits(x.replace(/s$/,''),w))<=(w.length>7?2:1))score=Math.max(score,s+w.length-3);else if(w.length>5&&x.includes(w))score=Math.max(score,s+w.length-4);}
    if(score>best.score)best={score,kit,word:w};}
  return best;
}
if(process.argv[2]){const lines=f=>readFileSync(f,'utf8').split('\n').map(l=>l.replace(/^\s*\d+[.)]\s*/,'').trim()).filter(Boolean),goals=lines(process.argv[2]),want=process.argv[3]&&lines(process.argv[3]);let n=0;
  goals.forEach((g,i)=>{const p=pick(g),ok=want&&want[i].split('|').includes(p.kit);if(ok)n++;if(!want||!ok)console.log(String(i+1).padStart(2)+'  '+g.slice(0,46).padEnd(47)+(p.kit||'-- none')+(want?'   wanted '+want[i]:''));});console.log(KITS.length+' kits, '+(want?n+' right of '+goals.length:goals.length+' goals'));}
