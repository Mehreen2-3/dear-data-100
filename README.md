# 100 Moments of Me

## About the Project

100 Moments of Me is a personal data visualisation project created using Processing (Java). It explores 100 observations of my emotions across different days and times, showing how my mood changes throughout everyday life.

The project is based on the idea that even ordinary experiences can influence how we feel. By recording these moments, I wanted to create a visual way of looking back at my emotions, recognising patterns and understanding what affects my mood.

## The Visualisation

The visualisation presents each emotional observation as a coloured circle on a timeline.

- **Position:** Shows the day and time when the observation took place.
- **Colour:** Represents the emotion recorded.
- **Circle size:** Represents the intensity of the emotion, from 1 to 5.
- **Hover interaction:** Hovering over a circle reveals more information, including the time, emotion, intensity and context.

A colour key identifies the different emotions, while an intensity key explains the different circle sizes. A progress indicator also shows how many observations are included.

## Emotions Recorded

The visualisation includes seven emotions:

- Happy
- Sad
- Stressed
- Calm
- Excited
- Tired
- Irritated

## Tools and Technologies

- Processing (Java)
- CSV data
- GitHub

## Project Structure

```text
dear-data-100/
│
├── MoodSketch.pde
│
└── data/
    └── mood_data.csv
```

## Running the Project

1. Download or clone this repository.
2. Open `MoodSketch.pde` in Processing.
3. Make sure `mood_data.csv` is inside the `data` folder.
4. Run the sketch to explore the visualisation.

## Purpose

This project uses personal data to explore the relationship between everyday experiences and emotions. It turns individual observations into a visual record that can be explored, compared and reflected upon.
