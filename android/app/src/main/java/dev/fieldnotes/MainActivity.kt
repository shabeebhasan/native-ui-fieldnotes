package dev.fieldnotes

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.background
import androidx.compose.foundation.selection.toggleable
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent { MaterialTheme(colorScheme = darkColorScheme()) { Studies(intent.getIntExtra("lab",0),intent.getBooleanExtra("capture",false)) } }
    }
}

@Composable
fun PlayerStudy() {
    var solid by rememberSaveable { mutableStateOf(false) }
    var playing by rememberSaveable { mutableStateOf(false) }
    val ink = Color(0xFF101329)
    Surface(Modifier.fillMaxSize(), color = Color(0xFF0A0F21), contentColor = Color.White) {
        Box(contentAlignment = Alignment.TopCenter) {
            Column(
                Modifier.safeDrawingPadding().widthIn(max = 540.dp).fillMaxWidth()
                    .verticalScroll(rememberScrollState()).padding(24.dp),
                verticalArrangement = Arrangement.spacedBy(24.dp)
            ) {
                Text("FIELDNOTES    /    01", style = MaterialTheme.typography.labelMedium)
                Text("Night radio", style = MaterialTheme.typography.headlineLarge)
                Box(Modifier.fillMaxWidth().heightIn(min = 320.dp).clip(RoundedCornerShape(32.dp))
                    .background(Brush.linearGradient(listOf(Color(0xFF534FDD), Color(0xFFFF326E), Color(0xFFFF9021))))
                    .padding(16.dp)) {
                    Box(Modifier.align(Alignment.Center).size(240.dp).background(Color(0xDDFFDB54), CircleShape))
                    Surface(
                        modifier = Modifier.align(Alignment.BottomCenter),
                        color = ink.copy(alpha = if (solid) 1f else 0.80f),
                        contentColor = Color.White,
                        shape = RoundedCornerShape(24.dp)
                    ) {
                        Row(Modifier.fillMaxWidth().padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
                            Column(Modifier.weight(1f)) {
                                Text("Afterglow", style = MaterialTheme.typography.titleMedium)
                                Text(if (playing) "Playing" else "Paused")
                            }
                            FilledIconButton(
                                onClick = { playing = !playing },
                                modifier = Modifier.size(48.dp),
                                colors = IconButtonDefaults.filledIconButtonColors(containerColor = Color.White, contentColor = ink)
                            ) {
                                if (playing) {
                                    Row(Modifier.semantics { contentDescription = "Pause" },
                                        horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                                        repeat(2) { Box(Modifier.size(5.dp, 18.dp).background(ink)) }
                                    }
                                }
                                else Icon(Icons.Default.PlayArrow, contentDescription = "Play")
                            }
                        }
                    }
                }
                Row(Modifier.toggleable(value = solid, role = Role.Switch, onValueChange = { solid = it })
                    .heightIn(min = 48.dp), verticalAlignment = Alignment.CenterVertically) {
                    Text("Solid controls", Modifier.weight(1f))
                    Switch(checked = solid, onCheckedChange = null)
                }
                Text("Switch surfaces and try the play button. This study simulates playback.")
            }
        }
    }
}
