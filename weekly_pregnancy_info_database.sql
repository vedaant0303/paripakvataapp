-- Weekly Pregnancy Development Information Database
-- This table stores week-by-week pregnancy development information

-- Drop table if exists (for clean reinstall)
DROP TABLE IF EXISTS weekly_pregnancy_info CASCADE;

-- Weekly Pregnancy Information Table
CREATE TABLE weekly_pregnancy_info (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    week_number INTEGER NOT NULL UNIQUE CHECK (week_number >= 1 AND week_number <= 42),
    trimester TEXT NOT NULL CHECK (trimester IN ('First Trimester', 'Second Trimester', 'Third Trimester')),
    
    -- Baby Development
    baby_size TEXT NOT NULL, -- e.g., "Size of a lemon"
    baby_length TEXT NOT NULL, -- e.g., "5.5 cm"
    baby_weight TEXT NOT NULL, -- e.g., "14 grams"
    fetal_development TEXT NOT NULL, -- Detailed development description
    
    -- Mother's Body
    mother_changes TEXT NOT NULL, -- What's happening to mom's body
    
    -- Tips array
    tips TEXT[] NOT NULL, -- Array of tips for this week
    
    -- Metadata
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create index for faster week lookups
CREATE INDEX IF NOT EXISTS idx_weekly_info_week ON weekly_pregnancy_info(week_number);

-- Enable Row Level Security
ALTER TABLE weekly_pregnancy_info ENABLE ROW LEVEL SECURITY;

-- Create policy to allow everyone to read
DROP POLICY IF EXISTS "Anyone can view weekly pregnancy info" ON weekly_pregnancy_info;
CREATE POLICY "Anyone can view weekly pregnancy info" 
    ON weekly_pregnancy_info FOR SELECT 
    USING (true);

-- Insert comprehensive week-by-week data (42 weeks)

-- First Trimester (Weeks 1-13)
INSERT INTO weekly_pregnancy_info (week_number, trimester, baby_size, baby_length, baby_weight, fetal_development, mother_changes, tips)
VALUES 
(1, 'First Trimester', 'Poppy seed', '0.1 mm', '<1 gram', 
 'Conception hasn''t happened yet, but this is the start of your pregnancy journey. Your body is preparing for ovulation.',
 'You may not notice any symptoms yet. Your body is preparing for conception during ovulation.',
 ARRAY['Start taking prenatal vitamins with folic acid', 'Avoid alcohol and smoking', 'Begin tracking your menstrual cycle', 'Maintain a healthy diet', 'Stay hydrated']),

(2, 'First Trimester', 'Sesame seed', '0.2 mm', '<1 gram',
 'Fertilization occurs! The egg and sperm unite to form a single cell called a zygote, which begins dividing rapidly.',
 'You might experience implantation bleeding as the fertilized egg attaches to the uterine wall. Breast tenderness may begin.',
 ARRAY['Continue prenatal vitamins', 'Avoid alcohol and recreational drugs', 'Limit caffeine intake', 'Get plenty of rest', 'Avoid raw fish and unpasteurized dairy']),

(3, 'First Trimester', 'Blueberry', '0.5 cm', '1 gram',
 'The embryo is developing rapidly. The neural tube, which becomes the brain and spinal cord, begins to form. Heart development starts.',
 'You may notice early pregnancy symptoms: fatigue, nausea, frequent urination, and mood swings. Hormone levels are rising rapidly.',
 ARRAY['Schedule your first prenatal appointment', 'Avoid hot tubs and saunas', 'Eat small, frequent meals if nauseous', 'Stay active with gentle exercise', 'Get 8-10 hours of sleep']),

(4, 'First Trimester', 'Raspberry', '1 cm', '2 grams',
 'The embryo has developed into distinct layers that will form organs. A primitive heart begins beating. Limb buds appear.',
 'Morning sickness may begin or intensify. Breast tenderness increases. You may feel more emotional due to hormonal changes.',
 ARRAY['Eat bland foods if experiencing nausea', 'Try ginger tea for morning sickness', 'Avoid strong smells that trigger nausea', 'Wear a supportive bra', 'Keep crackers by your bedside']),

(5, 'First Trimester', 'Apple seed', '1.3 cm', '3 grams',
 'The heart develops chambers and beats regularly. Brain, spinal cord, and nervous system continue developing. Facial features begin forming.',
 'Nausea and fatigue may peak. Frequent urination continues. Food aversions or cravings may develop.',
 ARRAY['Eat protein-rich snacks', 'Stay hydrated despite nausea', 'Rest when you feel tired', 'Avoid triggers for morning sickness', 'Consider acupressure wristbands for nausea']),

(6, 'First Trimester', 'Lentil', '1.5 cm', '4 grams',
 'Eyes, ears, and mouth are forming. Tiny limb buds will become arms and legs. The heart pumps blood. Brain waves can be detected.',
 'Morning sickness may be at its peak. Mood swings are common. Your metabolism is increasing.',
 ARRAY['Eat small meals throughout the day', 'Avoid greasy or spicy foods', 'Get fresh air when feeling nauseous', 'Talk to your doctor about severe vomiting', 'Practice relaxation techniques']),

(7, 'First Trimester', 'Blueberry', '2 cm', '5 grams',
 'Arms and legs are lengthening. Fingers and toes are forming. The brain is developing rapidly with 100 cells created every minute.',
 'Your uterus is growing (now the size of a lemon). Nausea and fatigue continue. You may notice increased saliva production.',
 ARRAY['Wear loose, comfortable clothing', 'Keep up with prenatal vitamins', 'Avoid foods that trigger nausea', 'Take short walks for energy', 'Stay positive - symptoms show baby is growing']),

(8, 'First Trimester', 'Kidney bean', '2.5 cm', '7 grams',
 'Baby is moving constantly (though you can''t feel it yet). Fingers and toes are webbed. Eyelids are forming. All organs are present.',
 'Your clothes may feel tighter. Bloating is common. Breast tenderness continues. You may experience headaches.',
 ARRAY['Drink plenty of water', 'Eat fiber-rich foods for digestion', 'Avoid tight waistbands', 'Take pregnancy-safe pain relievers if needed', 'Rest and relax when possible']),

(9, 'First Trimester', 'Grape', '3 cm', '10 grams',
 'Baby looks more human now. The tail has disappeared. Eyes are more developed. Heart has divided into four chambers.',
 'Morning sickness may start to ease slightly. Your uterus has doubled in size. Mood swings continue.',
 ARRAY['Continue healthy eating habits', 'Stay active with prenatal exercises', 'Practice stress management', 'Share your feelings with partner', 'Enjoy foods you can tolerate']),

(10, 'First Trimester', 'Strawberry', '4 cm', '14 grams',
 'All vital organs are formed and beginning to function. Bones are starting to harden. Baby can make small movements.',
 'Your uterus is now the size of a grapefruit. Visible veins may appear. Your appetite may increase.',
 ARRAY['Eat nutrient-dense foods', 'Avoid empty calories', 'Get enough calcium', 'Wear sunscreen (skin sensitivity increases)', 'Consider maternity bra if needed']),

(11, 'First Trimester', 'Fig', '5 cm', '18 grams',
 'Baby can open and close fists. Tooth buds are forming. The head is half the body length. Kidneys begin producing urine.',
 'Nausea may decrease. Energy levels may improve. Your uterus is filling your pelvis.',
 ARRAY['Continue prenatal care', 'Discuss genetic screening with doctor', 'Maintain dental health', 'Stay hydrated', 'Celebrate - you''re almost through first trimester!']),

(12, 'First Trimester', 'Lime', '6 cm', '23 grams',
 'Reflexes are developing. Baby can squint, open mouth, and move fingers. Intestines move into abdomen. Bone marrow produces blood cells.',
 'You may start to show a small bump. Morning sickness often improves. You might have more energy.',
 ARRAY['Take progress photos', 'Start thinking about announcing pregnancy', 'Research prenatal classes', 'Continue healthy lifestyle', 'Enjoy increased energy']),

(13, 'First Trimester', 'Peapod', '7.5 cm', '28 grams',
 'Fingerprints are forming. Baby can suck thumb. Vocal cords develop. The head is still large but body is catching up.',
 'You''re at the end of first trimester! Morning sickness typically improves. Your bump may be visible now.',
 ARRAY['Schedule second trimester screenings', 'Plan pregnancy announcement', 'Start shopping for maternity clothes', 'Discuss exercise routine with doctor', 'Celebrate this milestone!']),

-- Second Trimester (Weeks 14-27)
(14, 'Second Trimester', 'Lemon', '9 cm', '45 grams',
 'Baby''s face is becoming more defined. Eyebrows and hair are growing. Baby can make facial expressions. Kidneys produce urine.',
 'Welcome to second trimester! Energy levels typically improve. Morning sickness usually subsides. Appetite may increase.',
 ARRAY['Enjoy the "honeymoon phase" of pregnancy', 'Start moderate exercise routine', 'Eat balanced, nutritious meals', 'Stay hydrated', 'Consider pregnancy-safe skincare']),

(15, 'Second Trimester', 'Apple', '10 cm', '70 grams',
 'Baby can sense light. Legs are longer than arms now. Bones continue hardening. Baby makes breathing movements.',
 'You may feel your uterus about halfway between pubic bone and belly button. Stuffy nose is common.',
 ARRAY['Practice pelvic floor exercises', 'Use a humidifier for congestion', 'Avoid nasal decongestants without doctor approval', 'Maintain good posture', 'Stay active']),

(16, 'Second Trimester', 'Avocado', '12 cm', '100 grams',
 'Tiny bones in ears are formed - baby can hear! Eyes can move. Scalp pattern is developing. Nervous system is functioning.',
 'You might feel first movements (quickening)! Your bump is definitely showing now. Skin may darken in places.',
 ARRAY['Talk and sing to your baby', 'Protect skin from sun', 'Start bonding with baby through touch', 'Keep tracking movements', 'Enjoy feeling baby move']),

(17, 'Second Trimester', 'Pear', '13 cm', '140 grams',
 'Baby develops fingerprints and toe prints. Fat begins to form. Sweat glands are developing. Heart is regulated by brain.',
 'Round ligament pain may occur. You may feel baby''s movements more regularly. Your balance may change.',
 ARRAY['Wear supportive footwear', 'Be careful when changing positions', 'Stay hydrated to reduce cramping', 'Sleep on your side', 'Use a pregnancy pillow']),

(18, 'Second Trimester', 'Bell pepper', '14 cm', '190 grams',
 'Baby can yawn and hiccup. Ears stand out from head. Genitals are visible on ultrasound. Baby is very active.',
 'You may have anatomy scan this week! Back pain may develop. Your center of gravity is shifting.',
 ARRAY['Find out baby''s sex (if desired)', 'Practice good posture', 'Use pregnancy belt if back hurts', 'Start thinking about baby names', 'Take belly photos']),

(19, 'Second Trimester', 'Mango', '15 cm', '240 grams',
 'Protective coating (vernix) covers skin. Sensory development is progressing. Baby can hear your voice clearly.',
 'Your skin may feel itchy as it stretches. Dizziness may occur. You might feel baby''s movements daily now.',
 ARRAY['Use pregnancy-safe moisturizer for itchy skin', 'Move slowly to avoid dizziness', 'Eat iron-rich foods', 'Talk to baby regularly', 'Stay well-hydrated']),

(20, 'Second Trimester', 'Banana', '16.5 cm', '300 grams',
 'You''re halfway there! Baby has regular sleep-wake cycles. Can be startled by loud noises. Permanent teeth buds form.',
 'Your uterus reaches your belly button. You may feel baby hiccup. Vaginal discharge may increase.',
 ARRAY['Celebrate being halfway!', 'Wear breathable cotton underwear', 'Start planning nursery', 'Consider childbirth classes', 'Take a babymoon if desired']),

(21, 'Second Trimester', 'Carrot', '26.7 cm', '360 grams',
 'Baby can taste amniotic fluid. Bone marrow produces blood cells. Eyebrows and lids are fully formed. Movements are stronger.',
 'Your appetite may be strong. Leg cramps may occur at night. You might have vivid dreams.',
 ARRAY['Stretch before bed to prevent cramps', 'Eat calcium and magnesium-rich foods', 'Keep a dream journal if desired', 'Practice relaxation before sleep', 'Maintain balanced diet']),

(22, 'Second Trimester', 'Papaya', '27.8 cm', '430 grams',
 'Lips, eyelids, and eyebrows are more distinct. Eyes are formed but irises lack color. Baby looks like a miniature newborn.',
 'Your bump is obvious now. You may feel Braxton Hicks contractions. Belly button may protrude.',
 ARRAY['Learn to recognize Braxton Hicks', 'Stay hydrated to reduce contractions', 'Moisturize belly button area', 'Start pelvic floor exercises', 'Rest when needed']),

(23, 'Second Trimester', 'Grapefruit', '28.9 cm', '500 grams',
 'Baby can hear more sounds. Lungs are developing but not ready to function. Fat is depositing under skin. Very active.',
 'You may feel baby respond to sounds and touch. Swelling in feet and ankles is common.',
 ARRAY['Elevate feet when resting', 'Avoid standing for long periods', 'Play music for baby', 'Do gentle foot exercises', 'Wear comfortable shoes']),

(24, 'Second Trimester', 'Cantaloupe', '30 cm', '600 grams',
 'Baby''s face is almost fully formed. Lungs develop air sacs. Taste buds are forming. Baby has distinct sleep patterns.',
 'You may have glucose screening test. Skin may develop stretch marks. Your balance continues shifting.',
 ARRAY['Take glucose test as scheduled', 'Use stretch mark cream', 'Practice balance exercises safely', 'Eat small frequent meals', 'Monitor blood sugar if indicated']),

(25, 'Second Trimester', 'Cauliflower', '34.6 cm', '660 grams',
 'Baby''s hands are fully developed. Baby can grasp. Hair color and texture are developing. Spine is getting stronger.',
 'You may feel breathless as uterus pushes on diaphragm. Hemorrhoids may develop. Baby''s movements are strong.',
 ARRAY['Practice breathing exercises', 'Eat fiber to prevent constipation', 'Use pregnancy-safe hemorrhoid treatments', 'Sleep propped up if breathless', 'Maintain good posture']),

(26, 'Second Trimester', 'Lettuce head', '35.6 cm', '760 grams',
 'Baby''s eyes are beginning to open. Lungs are developing rapidly. Baby responds to touch through belly. Brain develops rapidly.',
 'You''re in the final week of second trimester! You may feel more tired. Restless leg syndrome may occur.',
 ARRAY['Get extra rest', 'Stretch legs before bed', 'Take iron if deficient', 'Prepare for third trimester', 'Stay active but don''t overdo it']),

(27, 'Second Trimester', 'Cauliflower', '36.6 cm', '875 grams',
 'Baby can open and close eyes. Lungs continue maturing. Baby has regular sleep-wake cycles. Can recognize your voice.',
 'Welcome to third trimester! You may experience more discomfort. Baby''s movements are very noticeable.',
 ARRAY['Start thinking about birth plan', 'Tour hospital or birthing center', 'Practice relaxation techniques', 'Buy nursing bras if planning to breastfeed', 'Rest as much as possible']),

-- Third Trimester (Weeks 28-42)
(28, 'Third Trimester', 'Eggplant', '37.6 cm', '1 kg',
 'Baby can blink and has eyelashes. Brain is developing billions of neurons. Baby may start positioning head-down.',
 'You''re in third trimester! More frequent urination returns. You may feel baby''s hiccups regularly.',
 ARRAY['Start kick counting daily', 'Pack hospital bag essentials', 'Attend childbirth classes', 'Pre-register at hospital', 'Practice birth positions']),

(29, 'Third Trimester', 'Butternut squash', '38.6 cm', '1.15 kg',
 'Baby''s muscles and lungs continue maturing. Baby can smile and frown. Brain controls body temperature.',
 'Back pain may increase. Sleep may be uncomfortable. Braxton Hicks may be more frequent.',
 ARRAY['Use pregnancy pillow for sleep', 'Practice prenatal yoga', 'Get prenatal massage if cleared', 'Try warm bath for back pain', 'Sleep on left side']),

(30, 'Third Trimester', 'Cabbage', '39.9 cm', '1.3 kg',
 'Baby''s brain wrinkles are forming. Bone marrow is producing red blood cells. Lanugo (body hair) is shedding.',
 'Your belly is growing rapidly. You may experience shortness of breath. Vivid dreams continue.',
 ARRAY['Eat small meals to reduce heartburn', 'Avoid lying down after eating', 'Stay upright for digestion', 'Limit spicy foods', 'Practice breathing exercises']),

(31, 'Third Trimester', 'Coconut', '41.1 cm', '1.5 kg',
 'All five senses are working. Baby processes information. Millions of neurons developing. Fat continues depositing.',
 'You may feel increased pelvic pressure. Frequent urination intensifies. You might be more emotional.',
 ARRAY['Do pelvic tilts for pressure relief', 'Empty bladder frequently', 'Talk about birth concerns', 'Finalize birth plan', 'Start perineal massage']),

(32, 'Third Trimester', 'Jicama', '42.4 cm', '1.7 kg',
 'Baby''s skin is becoming opaque. Fingernails and toenails are complete. Baby practices breathing movements.',
 'You may feel clumsy. Swelling may increase. Sleep quality decreases. Baby''s movements feel different.',
 ARRAY['Elevate feet regularly', 'Avoid salty foods', 'Nap when possible', 'Practice sleep positions', 'Monitor swelling levels']),

(33, 'Third Trimester', 'Pineapple', '43.7 cm', '1.9 kg',
 'Baby''s bones are hardening (except skull plates). Immune system is developing. Baby drinks amniotic fluid daily.',
 'Heartburn may be intense. You may leak colostrum. Braxton Hicks may feel stronger.',
 ARRAY['Use breast pads if leaking', 'Avoid triggers for heartburn', 'Time Braxton Hicks contractions', 'Stay hydrated', 'Practice relaxation daily']),

(34, 'Third Trimester', 'Cantaloupe', '45 cm', '2.1 kg',
 'Baby''s central nervous system is maturing. Lungs are nearly mature. Vernix (protective coating) thickens.',
 'You''re feeling very pregnant! Fatigue increases. You may have trouble finding comfortable positions.',
 ARRAY['Rest frequently', 'Use multiple pillows for support', 'Ask for help with tasks', 'Stay positive', 'Prepare freezer meals']),

(35, 'Third Trimester', 'Honeydew melon', '46.2 cm', '2.4 kg',
 'Baby''s kidneys are fully developed. Liver can process waste. Most physical development is complete. Gaining weight rapidly.',
 'You may feel baby drop (lightening). Breathing may be easier if baby drops. Pelvic pressure increases.',
 ARRAY['Notice if baby drops', 'Do gentle walks to encourage positioning', 'Practice breathing techniques', 'Finish nursery setup', 'Wash baby clothes']),

(36, 'Third Trimester', 'Romaine lettuce', '47.4 cm', '2.6 kg',
 'Baby is gaining about half a pound per week. Gums are rigid. Baby sheds most lanugo. Digestive system almost ready.',
 'You''re seeing doctor more frequently now. You may feel maximum discomfort. Nesting instinct may kick in.',
 ARRAY['Attend all prenatal appointments', 'Discuss labor signs with doctor', 'Install car seat', 'Stock up on diapers', 'Rest despite nesting urge']),

(37, 'Third Trimester', 'Swiss chard', '48.6 cm', '2.9 kg',
 'Baby is considered early term! Practices breathing, sucking, swallowing. Coordination is improving.',
 'Baby could come any time now! Watch for labor signs. You''re officially full term at 37 weeks.',
 ARRAY['Know signs of labor', 'Have hospital bag ready', 'Keep phone charged', 'Review birth plan', 'Rest as much as possible']),

(38, 'Third Trimester', 'Leek', '49.8 cm', '3 kg',
 'Baby is full term! Continuing to gain weight. Organs are ready for life outside. Meconium (first stool) is forming.',
 'Labor could start any day. You may lose mucus plug. Energy may surge (nesting).',
 ARRAY['Don''t go far from home', 'Time any contractions', 'Stay calm and prepared', 'Keep eating and resting', 'Trust your body']),

(39, 'Third Trimester', 'Mini watermelon', '50.7 cm', '3.3 kg',
 'Baby''s brain is still developing rapidly. Outer brain layer has matured. Waiting for labor signals.',
 'You''re SO ready to meet baby! Impatience is normal. Watch for water breaking or regular contractions.',
 ARRAY['Stay patient', 'Walk to encourage labor', 'Try relaxation techniques', 'Eat dates (may help with labor)', 'Rest before labor begins']),

(40, 'Third Trimester', 'Small pumpkin', '51.2 cm', '3.4 kg',
 'Your due date is here! Baby is ready to be born. All systems are go. Waiting for the right moment.',
 'This is your estimated due date! Only 5% of babies arrive on due date. Stay positive and relaxed.',
 ARRAY['Stay calm if due date passes', 'Continue monitoring baby movements', 'Walk daily', 'Rest when possible', 'Labor will start when ready']),

(41, 'Third Trimester', 'Pumpkin', '51.7 cm', '3.5 kg',
 'Baby is still gaining weight. May be getting a bit cramped. Fully developed and ready to meet you!',
 'You''re overdue but this is normal! Doctor will monitor you closely. Induction may be discussed.',
 ARRAY['Attend all monitoring appointments', 'Discuss induction options', 'Try natural labor starters (if approved)', 'Stay positive', 'Baby will come soon!']),

(42, 'Third Trimester', 'Watermelon', '52 cm', '3.6 kg',
 'Baby is definitely ready! Doctor will likely recommend induction if labor hasn''t started naturally.',
 'Induction is typically planned this week. You''ll meet your baby very soon!',
 ARRAY['Prepare mentally for induction', 'Know what to expect', 'Stay calm and positive', 'Follow doctor''s instructions', 'You''re about to meet your baby!']);

-- Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_weekly_pregnancy_info_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger for updated_at
DROP TRIGGER IF EXISTS update_weekly_pregnancy_info_updated_at_trigger ON weekly_pregnancy_info;
CREATE TRIGGER update_weekly_pregnancy_info_updated_at_trigger
    BEFORE UPDATE ON weekly_pregnancy_info
    FOR EACH ROW
    EXECUTE FUNCTION update_weekly_pregnancy_info_updated_at();

-- Verification query (run after insertion)
-- SELECT week_number, trimester, baby_size FROM weekly_pregnancy_info ORDER BY week_number;
