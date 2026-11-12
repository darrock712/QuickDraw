## Resources Used
Cite anything (website or other resource) or anyone that assisted you in creating your solution to this assignment.
Remember to include all online resources such as Stack Overflow, blogs, students in this class, or TAs and instructors who helped you during OH

- https://www.youtube.com/watch?v=rtS9pakm4ys&t=249s 
- https://api.flutter.dev/flutter/widgets/RepaintBoundary-class.html
- Save Canvas as image: https://stackoverflow.com/questions/50320479/flutter-how-would-one-save-a-canvas-custompainter-to-an-image-file
- https://api.flutter.dev/flutter/dart-ui/PictureRecorder-class.html
- https://m3.material.io/components/bottom-sheets/specs
- https://docs.flutter.dev/ui/assets/assets-and-images
- https://unsplash.com/documentation
- https://chatgpt.com/ (query generation)
- https://docs.flutter.dev/release/breaking-changes/buttons
- https://api.flutter.dev/flutter/painting/Gradient/stops.html
- TAs: Dhruv during OHs/sections and Ben during class times with help debugging.


## Reflection

The 4 requirements we included were: Stateless & stateful widgets (for different screens/views), Querying web services (Unsplash API image search), Drawing with Canvas, and Undo & Redo (for drawing).
We applied the gesture detecting from Drawing project in order to make the drawing functionality of the game, we used model-view-controller architecture in order to perform remote fetching over the web and access API resources and seperate it from our view code. Similarly, we use a multiprovider to make our controlling information and code also seperate from our several screens and able to persist data across them. We used what we learned about navigation to make screens that flowed to each other based on both timers and user input from button clicks and inkwell pressess.

We had to use alot of asyncronous methods in order to interact with the API, which really deepened our understanding of what was possible to do asyncrounously and challenged us to make screens which would provide seemless display to the user despite all the background work processing images. We also deepended our understanding of async functions by using them to read from a text file in order to fetch rules text. This was an implentation we didn't cover in class and expanded our understanding of what we could do with it. We also challeneged our understanding of timers since we needed them to trigger on the return of async functions, be able to trigger naviagation, and be disposed of properly since there a lot of screen changes and mutliple timer instances across them.

Reflecting what we learned about properties of people, everything is accesible via screen reader, including robust descriptions of all the images since the functionality of the app centers around pictures, and all of the font sizes are intended to be large as clearly visible to someone with lower eyesight. The fontsize was even tested by one of the developer's parents who have trouble reading phone screens and regualrly enhance font size. The app is deployable on both mobile and web and accepts mouse and finger drags for input. Our hope is that this makes the app accesible to people with different ranges of mobility and different prefered input types, but we did not test this. An example of a design tip we paid attention to was putting commonly used things close together and making small targets larger to increase assessibility and usability.

The most major change we made between our original design and the final was the guessing screen. We were originally going to have guessing screen be a drawer that pulled out from the side and was able to be opened by a small button in the top left hand corner of the drawing screen, which we would draw attention to by changing its color or animating it to move. Ourr main motivation for making it a drawer was that we wanted to player's drawing to still be visible during guessing so that players could compare the images and the drawing. We got feedback, however, that the side drawer design was confusing because it seemed like something that would be used for information or settings and that the guessing button was hard to find. This is why we swtiched it to a larger central button for guessing that appears when the drawing time ends, and a screen which comes up from the buttom, so it does not contexually feel like a rules page. We kept our orginal design goals because although the new guessing page completley covers the drawing, it is trivial to pull it down in oder to see the drawing again and look at them side by side. 

Next steps in making the app more accesible would include more tactile elements to it, so buzzing on button clicks and at the start and end of drawing a line to make it more obvious to those with low visiion, what is happening. We would also like to make the game settings more customizable so that users can set draw time and image time at the start of a game. This would make the challenge ratings customabile and allow for a wider range of people to enjoy the game. We would also love to add some music to the background of the game just because it would be fun and make the user experience more enjoyable. An alternative design choice we would like to explore in the future woule be to put the guessing images in a carousel on the same page as the drawing when time ends so that the user can scoll through the images next to the static drawing. This is less pages for the user to naviagte through and may provide an easier experience.

Overall for the class as a whole, we felt that the ability to make a fully functional app that can have multiple pages, store and process data, take user input, and display information in a multitude of ways was the most useful takeaway. The ability to create something wholistic is most useful because it means for future projects we may want to work on, making an app to go with it is a realistic option. Getting deep dives into more specific topics like animation or security would have been very cool, but walking away with a bigger picture understanding of interaction programming was very practical. 
Some future advice we would give to students:
-Make full use of the package of the week videos provided by flutter. They are really useful for finding functionality that makes the project go above and beyond.
-Medium has many full lenth articles describing how to achieve things in flutter which are very helpful. They are worth a read
-VSCode's ability to refactor widgets for you is lifesaving! A typical workflow can include buidling up where functionality of a widget is achived first and then widgets for appearnce and alignment are wrapped around it
-Refrencing other open source projects can be a helpful starting place, but don't get caught up on them. There are often design constraints present that don't apply to you and may not be immediately obvious.