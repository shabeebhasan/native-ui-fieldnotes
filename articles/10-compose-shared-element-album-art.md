# Shared element transitions for album art in Compose

Tap the middle cover, then watch the first frame of the detail screen. Does the artwork grow from the row you touched, or does a second copy fade in from somewhere else? A shared transition depends on both screens identifying the same object.

Study 10 keeps the list deliberately short. The three artworks are generated locally, so image loading cannot mask a bad key.

## Pair the two endpoints

SharedTransitionLayout wraps both versions of the screen. AnimatedContent provides a visibility scope for each version. Use the target state passed to the content lambda to decide which items to draw. During a transition the old and new content can coexist.

```kotlin
SharedTransitionLayout {
    AnimatedContent(selected,label="cover") { detail ->
        Column(verticalArrangement=Arrangement.spacedBy(14.dp)) {
            for(i in if(detail==null) listOf(0,1,2) else listOf(detail)) {
                Cover(i,Modifier.sharedElement(rememberSharedContentState("art-$i"),this@AnimatedContent,
                    boundsTransform={_,_-> tween(520) }).fillMaxWidth()
                    .height(if(detail==null) 108.dp else 320.dp)
                    .clickable { selected=if(detail==null) i else null }
                    .semantics { contentDescription=albums[i] })
                Text(albums[i],style=MaterialTheme.typography.titleMedium)
            }
        }
    }
}
```

[Open the source](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/android/app/src/main/java/dev/fieldnotes/Studies.kt#L203-L216)

The sample uses an integer because the fixture never changes order. For a real album, use its persistent ID. If the same album appears in both Recently Played and Favorites, include the section in the key so the outgoing match is unambiguous.

## Why a cover might look different halfway through

The sample redraws vector shapes inside the changing bounds. A real photo may instead have different crop rules on the thumbnail and the detail screen. Try using the same content scale at both ends before changing the duration. If you see a sharp jump near the end, inspect the destination aspect ratio and clipping.

## Test the reverse path

Tap the cover to open it. Use Android Back to return. Repeat with an immediate second tap and with system animations disabled. Check that the title still belongs to the selected album and that the list remains usable without motion. The demonstration uses a fixed three-item list. A long lazy list also needs to restore the source position before a reverse transition.

## Further reading

[Android · shared-elements](https://developer.android.com/develop/ui/compose/animation/shared-elements)

[Run study 10](https://github.com/shabeebhasan/native-ui-fieldnotes#run-locally) · [Watch the demo](https://shabeeb.baydot.net/blog/compose-shared-element-album-art/)
