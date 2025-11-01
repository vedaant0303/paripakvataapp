# Women's Diet Planner Feature - Setup Instructions

## Database Setup

Run the following SQL commands in your Supabase SQL Editor to create the necessary tables:

```sql
-- Women's health profiles table
CREATE TABLE IF NOT EXISTS womens_health_profiles (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) NOT NULL,
  name TEXT NOT NULL,
  age INTEGER NOT NULL,
  height_cm DECIMAL NOT NULL,
  weight_kg DECIMAL NOT NULL,
  bmi DECIMAL NOT NULL,
  menstrual_cycle_status TEXT NOT NULL CHECK (menstrual_cycle_status IN ('regular', 'irregular')),
  is_pregnant BOOLEAN DEFAULT false,
  is_breastfeeding BOOLEAN DEFAULT false,
  hormonal_disorders TEXT[], -- Array of disorders
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  profile_expires_at TIMESTAMP WITH TIME ZONE DEFAULT (NOW() + INTERVAL '15 days')
);

-- Diet plans table
CREATE TABLE IF NOT EXISTS womens_diet_plans (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) NOT NULL,
  profile_id UUID REFERENCES womens_health_profiles(id) NOT NULL,
  plan_name TEXT NOT NULL,
  description TEXT,
  duration_days INTEGER DEFAULT 15,
  total_calories INTEGER NOT NULL,
  protein_g INTEGER NOT NULL,
  carbs_g INTEGER NOT NULL,
  fats_g INTEGER NOT NULL,
  special_nutrients JSONB, -- For pregnancy/breastfeeding needs
  daily_meals JSONB NOT NULL, -- Store entire meal plan structure
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  is_active BOOLEAN DEFAULT true
);

-- Daily meals tracking
CREATE TABLE IF NOT EXISTS womens_daily_meals (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) NOT NULL,
  diet_plan_id UUID REFERENCES womens_diet_plans(id) NOT NULL,
  date DATE NOT NULL,
  day_number INTEGER NOT NULL,
  meal_type TEXT NOT NULL,
  food_name TEXT NOT NULL,
  calories INTEGER NOT NULL,
  protein_g DECIMAL NOT NULL,
  carbs_g DECIMAL NOT NULL,
  fats_g DECIMAL NOT NULL,
  quantity TEXT,
  is_completed BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE womens_health_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE womens_diet_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE womens_daily_meals ENABLE ROW LEVEL SECURITY;

-- Create policies
CREATE POLICY "Users can manage their own health profiles" ON womens_health_profiles
FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Users can manage their own diet plans" ON womens_diet_plans
FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Users can manage their own daily meals" ON womens_daily_meals
FOR ALL USING (auth.uid() = user_id);
```

## Features Implemented

### 1. **Health Profile Management**
- Create personalized health profiles with:
  - Personal info (name, age, height, weight, BMI)
  - Menstrual cycle status (regular/irregular)
  - Pregnancy status
  - Breastfeeding status
  - Hormonal disorders (PCOS, PCOD, Thyroid, Diabetes, etc.)
- Automatic BMI calculation
- Profile expires after 15 days
- Users must create new profile after expiration

### 2. **AI-Powered Diet Plan Generation**
- Uses Google Gemini AI to generate personalized 15-day diet plans
- Considers:
  - BMI and body composition
  - Hormonal health
  - Pregnancy/breastfeeding nutritional needs
  - Specific hormonal disorders
  - Indian food preferences
- Each day includes:
  - Breakfast
  - Mid-Morning Snack
  - Lunch
  - Evening Snack
  - Dinner
- Detailed nutritional information (calories, protein, carbs, fats)

### 3. **Diet Plan Viewing**
- Beautiful UI to browse through 15 days
- Day-by-day meal viewing
- Expandable meal cards showing:
  - Food items
  - Portion sizes
  - Calorie content
  - Macronutrient breakdown
- Color-coded meal types
- Total daily calorie summary

### 4. **Special Nutritional Support**
- **For Pregnant Women**:
  - Increased calories (300-500 kcal/day)
  - Extra folic acid, iron, calcium
  - DHA for baby's brain development
  - Protein-rich foods

- **For Breastfeeding Mothers**:
  - Additional 500 kcal/day
  - Increased protein and hydration
  - Calcium and iron-rich foods
  - Lactation-supporting foods

- **For Hormonal Disorders**:
  - PCOS/PCOD: Low GI foods, anti-inflammatory
  - Thyroid: Iodine-rich, selenium foods
  - Diabetes: Low sugar, high fiber

### 5. **Profile Expiration System**
- Profiles automatically expire after 15 days
- Countdown display showing days remaining
- Automatic prompts to create new profile
- Ensures diet plans stay current with health status

## How to Use

### Initial Setup
1. Run the SQL script in Supabase SQL Editor
2. Launch the app and navigate to Diet Planner
3. Create your health profile
4. AI generates personalized 15-day diet plan

### Daily Usage
1. Open Diet Planner from dashboard
2. Select the current day (Day 1, Day 2, etc.)
3. View all meals for the day
4. Expand meal cards for detailed nutrition info
5. Follow the meal plan

### After 15 Days
1. Profile expires automatically
2. App prompts to create new profile
3. Update your current health information
4. Get a fresh 15-day diet plan

## UI Features

### Dashboard Card
- Green-themed card matching app design
- Restaurant icon
- Quick access to diet planner

### Health Profile Form
- Clean, organized input fields
- Validation for all inputs
- Chip selection for hormonal disorders
- Toggle switches for pregnancy/breastfeeding
- Automatic BMI calculation

### Diet Plan View
- Gradient header with plan info
- Horizontal day selector (Day 1-15)
- Calorie and macro summary
- Color-coded meal cards:
  - 🟠 Orange: Breakfast
  - 🟢 Green: Lunch
  - 🟣 Purple: Dinner
  - 🔵 Blue: Snacks
- Expandable meal details
- Nutrient badges (P/C/F)

### Profile Info Dialog
- Quick view of all health details
- Days remaining countdown
- Accessible from app bar

## Benefits

✅ **Personalized Nutrition**: AI-generated plans based on individual health  
✅ **Women's Health Focus**: Addresses hormonal, pregnancy, breastfeeding needs  
✅ **15-Day Variety**: Different meals each day to prevent boredom  
✅ **Indian Cuisine**: Familiar, locally available ingredients  
✅ **Detailed Tracking**: Complete nutritional information  
✅ **Stay Current**: 15-day expiration ensures plans match current health  
✅ **Easy to Follow**: Clear day-by-day breakdown  
✅ **Scientific Approach**: Balanced macros and special nutrients  

## Tips for Best Results

1. **Be Honest**: Provide accurate health information
2. **Update Regularly**: Create new profile every 15 days
3. **Follow Consistently**: Stick to the meal plan
4. **Stay Hydrated**: Drink plenty of water
5. **Consult Doctor**: For serious health conditions
6. **Track Progress**: Monitor how you feel with the diet
7. **Adjust Portions**: Based on your activity level

## Technical Notes

- Diet plans stored as JSONB for flexibility
- AI generation may take 10-30 seconds
- Requires active internet for AI generation
- Profiles automatically expire for data freshness
- Row-level security ensures data privacy

## Troubleshooting

**Issue**: AI generation fails  
**Solution**: Check internet connection, try again

**Issue**: Profile expired  
**Solution**: Create new profile (normal after 15 days)

**Issue**: Can't see meals for certain days  
**Solution**: Ensure AI generated all 15 days, regenerate if needed

## Future Enhancements (Potential)

- Meal completion tracking
- Shopping list generation
- Recipe details
- Water intake reminders
- Exercise integration
- Progress photos
- Weight tracking over time
