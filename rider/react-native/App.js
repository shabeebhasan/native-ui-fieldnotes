import React, {useState, useRef, useEffect} from 'react';
import {Image, View, ScrollView, Pressable, Text, useWindowDimensions, StatusBar} from 'react-native';

const art = {
  sky: require('./art/sky.png'), town: require('./art/town.png'),
  street: require('./art/street.png'), shadow: require('./art/shadow.png'),
  wheel: require('./art/wheel.png'), scarf: require('./art/scarf.png'),
  rider: require('./art/rider.png'),
};
const plum = '#242032';
const row = {flexDirection:'row', justifyContent:'space-between'};
const small = {fontSize:13, fontWeight:'700', color:plum};

function useRide(paused) {
  const bank = useRef(0);
  const [time, setTime] = useState(0);
  useEffect(() => {
    if (paused) return;
    let id, start;
    const base = bank.current;
    function tick(ms) {
      start ??= ms;
      bank.current = base + (ms - start) / 1000;
      setTime(bank.current);
      id = requestAnimationFrame(tick);
    }
    id = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(id);
  }, [paused]);
  return time;
}

export default function App() {
  const [paused, pause] = useState(false);
  const t = useRide(paused);
  const s = useWindowDimensions().width / 390;
  const d = 155 * t;
  const bob = 1.65 * Math.sin(d / 12);
  const sprite = (name, x, y, w, h, angle=0, key=name) =>
    <Image key={key} accessible={false} source={art[name]} fadeDuration={0} resizeMode="stretch"
      style={{position:'absolute', left:0, top:0, width:s*w, height:s*h,
        transformOrigin:name==='scarf' ? 'right center' : 'center center',
        transform:[{translateX:x*s},{translateY:y*s},{rotate:angle+'rad'}]}}/>;
  return <ScrollView contentInsetAdjustmentBehavior="never" style={{backgroundColor:'#fff9eb'}}>
    <StatusBar barStyle="dark-content"/>
    <View style={{height:420*s,overflow:'hidden'}}>
      {sprite('sky',0,0,390,420)}
      {[0,780].map(x=>sprite('town',x-(d*0.24)%780,0,780,420,0,'town'+x))}
      {[0,780].map(x=>sprite('street',x-d%780,0,780,420,0,'road'+x))}
      {sprite('shadow',58,368,270,20)}
      {[93,236].map(x=>sprite('wheel',x,317,60,60,d/30,'tire'+x))}
      {sprite('scarf',88,184+bob,76,28,Math.sin(t*10)*7*Math.PI/180)}
      {sprite('rider',0,bob,390,420)}
      <View style={{...row,paddingHorizontal:24,top:60*s,alignItems:'center'}}>
        <Text style={{fontSize:30,fontWeight:'900',color:plum}}>Saffron.</Text>
        <Text style={small}>REACT NATIVE   /   03</Text>
      </View>
    </View>
    <View style={{padding:25,gap:19}}>
      <View style={row}><Text style={small}>ORDER  #0812</Text>
        <Text style={{...small,color:'#116951'}}>{paused?'PAUSED':'●  ON THE WAY'}</Text></View>
      <Text style={{fontSize:35,fontWeight:'900',color:plum}}>Dinner’s rolling.</Text>
      <Text style={{fontSize:16,color:plum}}>Margherita  ×  1     /     Basil soda  ×  2</Text>
      <View style={{height:7,borderRadius:8,backgroundColor:'#e7ddd1'}}>
        <View style={{height:7,borderRadius:8,backgroundColor:'#ff8c18',width:(100*(t%14)/14)+'%'}}/>
      </View>
      <View style={row}><Text style={small}>Forno</Text><Text style={small}>Olive Street</Text></View>
      <Pressable accessibilityRole="button" onPress={()=>pause(!paused)}
        style={{backgroundColor:plum,borderRadius:36,padding:18}}>
        <Text style={{textAlign:'center',fontSize:17,fontWeight:'700',color:'white'}}>{paused?'Resume ride  ▶':'Pause ride  Ⅱ'}</Text>
      </Pressable>
    </View>
  </ScrollView>;
}
