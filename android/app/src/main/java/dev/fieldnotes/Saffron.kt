package dev.fieldnotes

import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.*
import kotlin.math.*

private val plum = Color(0xff242032)

@Composable
fun SaffronRide() {
    var paused by remember { mutableStateOf(false) }
    val elapsed = remember { mutableDoubleStateOf(0.0) }
    LaunchedEffect(paused) {
        if (!paused) {
            val base = elapsed.doubleValue
            val start = withFrameNanos { it }
            while (true) withFrameNanos { elapsed.doubleValue = base + (it - start) / 1e9 }
        }
    }
    CompositionLocalProvider(LocalContentColor provides plum) {
        Column(Modifier.fillMaxSize().background(Color(0xfffff9eb)).verticalScroll(rememberScrollState())) {
            BoxWithConstraints(Modifier.fillMaxWidth().aspectRatio(390f/420).graphicsLayer { clip = true }) {
                val scale = maxWidth.value / 390f
                @Composable fun sprite(id: Int, w: Int, h: Int, x: Int = 0, y: Int = 0,
                                       speed: Double = 0.0, bounce: Boolean = false) {
                    Image(painterResource(id), null, Modifier.wrapContentSize(androidx.compose.ui.Alignment.TopStart, unbounded = true)
                        .requiredSize((w*scale).dp,(h*scale).dp)
                        .graphicsLayer {
                            val t = elapsed.doubleValue
                            val d = t * 155
                            translationX = ((x - d * speed % 780) * scale * density).toFloat()
                            translationY = ((y + if (bounce) 1.65 * sin(d/12) else 0.0) * scale * density).toFloat()
                            if (id == R.drawable.wheel) rotationZ = Math.toDegrees(d/30).toFloat()
                            if (id == R.drawable.scarf) {
                                transformOrigin = androidx.compose.ui.graphics.TransformOrigin(1f,0.5f)
                                rotationZ = (7 * sin(t*10)).toFloat()
                            }
                        })
                }
                sprite(R.drawable.sky,390,420)
                repeat(2) { sprite(R.drawable.town,780,420,780*it,speed=0.24) }
                repeat(2) { sprite(R.drawable.street,780,420,780*it,speed=1.0) }
                sprite(R.drawable.shadow,270,20,58,368)
                for (x in listOf(93,236)) sprite(R.drawable.wheel,60,60,x,317)
                sprite(R.drawable.scarf,76,28,88,184,bounce=true)
                sprite(R.drawable.rider,390,420,bounce=true)
                Row(Modifier.fillMaxWidth().padding(horizontal=24.dp).padding(top=(60*scale).dp),
                    horizontalArrangement = Arrangement.SpaceBetween) {
                    Text("Saffron.",fontWeight=FontWeight.Black,fontSize=30.sp)
                    Text("COMPOSE   /   02",Modifier.padding(top=13.dp),fontWeight=FontWeight.Bold,fontSize=12.sp)
                }
            }
            Column(Modifier.padding(24.dp).navigationBarsPadding(),verticalArrangement=Arrangement.spacedBy(18.dp)) {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text("ORDER  #0812",fontWeight=FontWeight.Bold,fontSize=13.sp)
                    Text(if(paused) "PAUSED" else "●  ON THE WAY",color=Color(0xff116951),fontWeight=FontWeight.Bold,fontSize=13.sp)
                }
                Text("Dinner’s rolling.",fontWeight=FontWeight.Black,fontSize=34.sp)
                Text("Margherita  ×  1     /     Basil soda  ×  2")
                LinearProgressIndicator(progress = { (elapsed.doubleValue % 14 / 14).toFloat() },
                    modifier=Modifier.fillMaxWidth(),color=Color(0xffff8c18),trackColor=Color(0xffe7ddd1))
                Row(Modifier.fillMaxWidth(),horizontalArrangement=Arrangement.SpaceBetween) {
                    Text("Forno"); Text("Olive Street")
                }
                Button({ paused = !paused },Modifier.fillMaxWidth().height(56.dp),
                    colors=ButtonDefaults.buttonColors(containerColor=plum,contentColor=Color.White)) {
                    Text(if(paused) "Resume ride  ▶" else "Pause ride  Ⅱ",fontSize=17.sp)
                }
            }
        }
    }
}
