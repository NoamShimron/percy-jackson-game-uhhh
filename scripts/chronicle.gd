extends RefCounted
const regions=["Port Selene","Sanctuary of Asterion","Whisper Wood","Temple of Hours","Mount Ossa","Lake Mneme","Etna Forge","The Fold","Asphodel","Court of Witness"]
const gods=["Zeus","Poseidon","Hades","Athena","Apollo","Ares","Hermes","Hephaestus"]
const colors=["96edff","30e6d7","bb82ff","fff0a6","ffb329","ff454b","bdff99","ff7e33"]
const names=[
	["Fork","Thunderhead","Sky vault","Static veil","Downburst","Tempest"],
	["Needle","Whirlpool","Surf","Breakwater","Fault","Deluge"],
	["Obol","Grave fog","Burial","Shade pact","Toll","Night ferry"],
	["Sightline","Phalanx","Feint","Palladium","Edict","Checkmate"],
	["Sunshaft","Dawn","Zenith","Paean","Lyre","Noon"],
	["Rend","Blood pit","Rush","Iron will","Roar","Red host"],
	["Ricochet","Mirage","Relay","False face","Slipstream","Thousand roads"],
	["Rivet","Kiln","Piston","Automaton","Bellows","Caldera"]]
const mastery=["Power","Precision","Control","Range","Duration","Efficiency","Area","Casting speed","Environment"]

const chapters=["I   /   Seventeen minutes","II   /   The empty cradle","III   /   A house on fire","IV   /   Names for the dead","V   /   What comes after","After the oath"]
# Chapter, region, encounter (-1 dialogue, -2 claim, -3 siege, -4 ending), objective, testimony, opposed answers
const story=[
	[0,0,-1,"Read the station clock","At seventeen, you should have drowned with the night bus. Your phone is full of pictures of a girl with your eyes. In each one, your hand rests on empty air.\n\nMIRA    You came back alone. Tell me you still remember your sister.","I remember her laugh.","I was an only child."],
	[0,1,-1,"Follow Mira north to Asterion","ORSA    Our bowl shows a god in every child's reflection. Look. Eight ripples, and the bronze has cracked.\n\nION    Stop testing the kid. Something followed us out of the gorge. It keeps asking which one smells of tomorrow.","Stand beside Ion.","Ask who left the gate open."],
	[0,2,0,"Silence the Lernaean in Whisper Wood"],
	[1,2,-1,"Question the severed mouths","MIRA    Each throat knew a different version of that night. In one I was driving. In one your sister saved us all. The gods promised to remember every mortal who paid for a miracle.\n\nSomeone's been cutting names out of the promise.","Carry the names myself.","Give the names to the temple."],
	[1,3,-1,"Find the sundial without a shadow","ION    I found the passenger list under my pillow. My father says burn it. Your sister signed on the line for the driver, a man she never met. Would you take her place if you could?","Yes. No more empty seats.","No. Nobody should have to."],
	[1,4,1,"Bring down the Chimera on Ossa"],
	[1,4,-2,"Stand in the broken sun","ORSA    Speak your name into the wind. See whose breath comes back. The silence was protection. Your parent hid you from the collector, and left your sister in plain sight.","Accept the inheritance.","Take the power on my own terms."],
	[2,1,-3,"Return to defend Asterion"],
	[2,1,-1,"Find Ion among the ashes","ION    I handed Aporos the gate key. He brought back a minute of my mother. Her hands smelled of fennel. I thought a minute was worth a door.\n\nMIRA    A hundred beds are cold. We don't even know which ones used to be warm.","Give Ion a chance to repair it.","Exile Ion from the watch."],
	[2,5,-1,"Dive into Lake Mneme","A girl in the flooded archive mouths a word. Eleni. Your sister's name. On the wall, a law in a child's careful hand.\n\nFOR EVERY MIRACLE A WITNESS SHALL LIVE AS LONG AS THE HURT.\n\nThe last witness has lived for three thousand years.","Break the glass for her.","Copy the law before it sinks."],
	[2,6,2,"Stop Talos at the furnace"],
	[3,7,3,"Defeat the Horned Architect"],
	[3,7,-1,"Walk the last fold","APOROS    They made me the witness. I have felt every widow reach across a bed. Every child listen for a footstep. Zeus signed once. My hands have never stopped shaking.\n\nWhen I erase a debt the pain ends. So does the debtor. Tell me a kinder arithmetic.","Let the gods feel it too.","Give us back our dead."],
	[3,8,4,"Survive the Judge of the Fare"],
	[4,8,-1,"Speak to Eleni at the black shore","ELENI    I pulled seventeen people out of the bus. I would do it again. Don't put me back if it means another girl has to sit here counting the fare.\n\nMIRA    There's a path south. It only casts a shadow if two people walk it together.","Promise to share the burden.","Promise to end the bargain."],
	[4,9,5,"Face Aporos in the Court of Witness"],
	[4,9,-4,"Write the final clause","APOROS    Here is the stylus. Put me back to work, or close the book. If anyone remembers how to carry grief together, there might be room in the margin.","Restore the witness.","End divine intervention."]]
const endings=["The long watch","The last miracle","A thousand hands"]
const epilogues=["Eleni comes home on the first bus. At breakfast you set a third cup on the table for Aporos. Somewhere under the earth he feels the tea grow cold. Each year you take his chair for a day.","The sea keeps its dead. For the first time in three thousand years Aporos sleeps. At the new station a bronze plaque holds seventeen names. No god keeps it clean. You do.","Mira takes a line. Ion takes two. By sunrise the oath is written on a thousand palms, mortal and divine. Eleni steps off the bus into a crowd of strangers who all know her name."]
const claims=["The weather kneels. Thunder spells your sister's name.","The sea rises in the shape of a hand beneath you.","A second shadow lifts a coin from your tongue.","An owl unfolds from the angles between stars.","You see tomorrow. For once it sees you too.","Every scar on the mountain opens red.","You arrive at your own side a heartbeat early.","The bronze in your blood sings like a struck bell."]
const people=[
	["Mira","Cartographer","I draw the coast twice a day. The missing streets are where I find my friends."],
	["Ion","Gate runner","I can beat anyone to the gate. It's coming back that gets me."],
	["Orsa","Oath keeper","A promise has two edges. Hold it by the middle."],
	["Phaon","River envoy","They put my river in a pipe. It still dreams of the sea."],
	["Kleo","Oracle","I lied about the flood. It was the only way to get the old men uphill."],
	["Thais","Dream diver","My brother dreams in the first person plural. Someone's in there with him."],
	["Simos","Satyr","I ate the pears. I didn't eat the shepherd."],
	["Aglaia","Smith","I can mend a cracked bell. Give me a sound it remembers."],
	["Doro","Archer","My arrows never miss. They sometimes come back to wait for a better answer."],
	["Linos","Healer","I have one dose. Two patients. Help me decide."],
	["Nysa","Peddler","Coins from the dead have faces on both sides."],
	["Bion","Lamp bearer","We swear to bring daylight below. Nobody said it had to be the sun."],
	["Xanthe","Charioteer","The west stable calls us thieves. Race me for the truth."],
	["Petros","Stonemason","My statues keep turning to face the town."],
	["Echo","Last syllable","Stay. That's the last word he said. I want a second one."]]
# title, destination, challenge, responses, outcomes
const quests=[
	["Yesterday's village",0,"read","Return the lost day","Leave the village in peace","The town remembers a funeral. Someone brings bread.","The bakers invent a festival to fill the gap."],
	["A fork in the stream",5,"seal","Free the springs","Irrigate the fields","Phaon can taste salt again.","The wheat grows blue. Phaon refuses the tithe."],
	["Honest smoke",3,"read","Expose the oracle","Confirm her warning","Kleo loses her robes and gains a name.","The hill fills with tents before the rain."],
	["Sleepwalkers",2,"fight","Wake both dreamers","Lock the spirit away","A boy and an old sailor wake laughing.","Thais sleeps without voices for the first time."],
	["Hoofprints",2,"read","Show the wolf tracks","Hide the broken crook","Simos is free to sing again.","The shepherd slips home under cover of dusk."],
	["A ringing debt",6,"seal","Ring the curfew","Melt the bronze","A bell calls home the nameless.","Aglaia stamps a hundred tiny shields."],
	["Never touch the earth",4,"air","Shoot while airborne","Name the sky as ground","Doro asks for a lesson.","The judges spend the winter arguing."],
	["The last cup",1,"focus","Split the dose","Trust the healer","Both recover, slowly.","Linos gives up his own medicine."],
	["A face for Charon",8,"fight","Return the fare","Mint a new coin","A stranger gets a seat.","The ferryman accepts your forgery with a wink."],
	["Borrowed daylight",7,"seal","Reflect the sky","Bring a lantern","The stone remembers noon.","A moth leads three miners home."],
	["West against east",0,"run","Share the wreath","Keep the victory","Two stables eat at one table.","The west demands a rematch."],
	["The backward gaze",9,"read","Give Echo your voice","Write her a letter","Echo speaks your name in a new tense.","She folds the letter into a little boat."]]
const relics=["Glass laurel • stronger blows, fragile skin","Winged coin • free dodges, no natural healing","Empty cup • double energy flow, half stamina recovery","Thread of Ariadne • recall from battle, lose coins"]
const lore=["The bus ticket reads 00:17 on both sides.","Asterion opened the first gate for a child with no shadow.","The first olive grew from an unspoken apology.","The Hours cut sundials from the bones of promises.","Ossa once carried a mountain on its shoulders.","Every drop of Mneme remembers a different coast.","Talos bled through a nail in his ankle.","The architect built a door for every regret.","Here a name weighs exactly one obol.","The oldest throne has the shape of an empty chair."]

