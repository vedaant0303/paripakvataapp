-- Dynamic Mental Health Resources Database
-- Expanded version with more resources that can be added/edited dynamically

-- First, let's add more columns to make resources more dynamic
ALTER TABLE mental_health_resources 
ADD COLUMN IF NOT EXISTS category VARCHAR(50),
ADD COLUMN IF NOT EXISTS image_url TEXT,
ADD COLUMN IF NOT EXISTS is_active BOOLEAN DEFAULT true,
ADD COLUMN IF NOT EXISTS sort_order INTEGER DEFAULT 0,
ADD COLUMN IF NOT EXISTS target_audience TEXT[], -- e.g., ['pregnant', 'postpartum', 'all']
ADD COLUMN IF NOT EXISTS tags TEXT[]; -- e.g., ['anxiety', 'depression', 'support']

-- Add indexes for better performance
CREATE INDEX IF NOT EXISTS idx_resources_category ON mental_health_resources(category);
CREATE INDEX IF NOT EXISTS idx_resources_active ON mental_health_resources(is_active);
CREATE INDEX IF NOT EXISTS idx_resources_type ON mental_health_resources(resource_type);

-- Update existing resources with new fields
UPDATE mental_health_resources SET 
    category = 'Emergency Support',
    target_audience = ARRAY['all'],
    tags = ARRAY['crisis', 'emergency', 'suicide'],
    sort_order = 1
WHERE title LIKE '%National Suicide%';

UPDATE mental_health_resources SET 
    category = 'Crisis Support',
    target_audience = ARRAY['all'],
    tags = ARRAY['crisis', 'domestic violence', 'safety'],
    sort_order = 2
WHERE title LIKE '%Domestic Violence%';

UPDATE mental_health_resources SET 
    category = 'Mental Health Support',
    target_audience = ARRAY['all'],
    tags = ARRAY['anxiety', 'depression', 'general support'],
    sort_order = 3
WHERE title LIKE '%Mental Health Helpline%';

UPDATE mental_health_resources SET 
    category = 'Maternal Support',
    target_audience = ARRAY['pregnant', 'postpartum'],
    tags = ARRAY['postpartum', 'maternal health', 'depression'],
    sort_order = 4
WHERE title LIKE '%Postpartum%';

UPDATE mental_health_resources SET 
    category = 'Online Therapy',
    target_audience = ARRAY['all'],
    tags = ARRAY['therapy', 'online', 'professional'],
    sort_order = 5
WHERE title LIKE '%BetterHelp%';

UPDATE mental_health_resources SET 
    category = 'Meditation & Mindfulness',
    target_audience = ARRAY['all'],
    tags = ARRAY['meditation', 'mindfulness', 'relaxation'],
    sort_order = 6
WHERE title LIKE '%Headspace%';

UPDATE mental_health_resources SET 
    category = 'Support Community',
    target_audience = ARRAY['all'],
    tags = ARRAY['community', 'support group', 'peer support'],
    sort_order = 7
WHERE title LIKE '%7 Cups%';

-- Insert additional resources to make it more comprehensive
INSERT INTO mental_health_resources (title, description, resource_type, contact_info, category, target_audience, tags, sort_order, is_active)
VALUES 
-- Crisis & Emergency (1-5)
('Crisis Text Line', 'Free 24/7 crisis support via text message. Text HOME to 741741 to connect with a Crisis Counselor.', 'helpline', 'Text: HOME to 741741', 'Emergency Support', ARRAY['all'], ARRAY['crisis', 'text support', 'emergency'], 8, true),

('SAMHSA National Helpline', 'Substance Abuse and Mental Health Services Administration''s free, confidential, 24/7 treatment referral and information service.', 'helpline', '1-800-662-4357', 'Emergency Support', ARRAY['all'], ARRAY['substance abuse', 'mental health', 'treatment'], 9, true),

-- Maternal & Women's Health (6-12)
('Postpartum Support International (PSI)', 'The world''s leading nonprofit dedicated to helping families suffering from postpartum depression and anxiety.', 'helpline', '1-800-944-4773', 'Maternal Support', ARRAY['pregnant', 'postpartum'], ARRAY['postpartum', 'depression', 'anxiety', 'maternal'], 10, true),

('Pregnancy & Infant Loss Support', 'Compassionate support for families experiencing miscarriage, stillbirth, or infant loss.', 'support_group', 'https://nationalshare.org', 'Maternal Support', ARRAY['pregnant', 'postpartum'], ARRAY['pregnancy loss', 'grief', 'support'], 11, true),

('La Leche League', 'Breastfeeding support and information for mothers, including emotional support during postpartum.', 'support_group', 'https://www.llli.org', 'Maternal Support', ARRAY['postpartum'], ARRAY['breastfeeding', 'maternal health'], 12, true),

('Mom''s Mental Health Matters', 'Resources and support specifically for maternal mental health during pregnancy and postpartum.', 'article', 'https://www.momsmhmatters.org', 'Maternal Support', ARRAY['pregnant', 'postpartum'], ARRAY['maternal mental health', 'resources'], 13, true),

-- Therapy & Professional Help (13-18)
('Talkspace', 'Online therapy platform connecting you with licensed therapists via text, voice, or video.', 'app', 'https://www.talkspace.com', 'Online Therapy', ARRAY['all'], ARRAY['therapy', 'online', 'licensed therapist'], 14, true),

('Psychology Today Therapist Finder', 'Find therapists, psychiatrists, and treatment centers in your area. Filter by specialty and insurance.', 'article', 'https://www.psychologytoday.com/us/therapists', 'Professional Help', ARRAY['all'], ARRAY['therapist finder', 'psychiatrist', 'local'], 15, true),

('Open Path Collective', 'Affordable therapy with sessions ranging from $30-$80. Network of therapists committed to accessible mental healthcare.', 'article', 'https://openpathcollective.org', 'Online Therapy', ARRAY['all'], ARRAY['affordable therapy', 'sliding scale'], 16, true),

-- Apps & Digital Tools (19-25)
('Calm', 'Meditation, sleep stories, breathing exercises, and relaxation techniques. Great for anxiety and sleep issues.', 'app', 'https://www.calm.com', 'Meditation & Mindfulness', ARRAY['all'], ARRAY['meditation', 'sleep', 'anxiety relief'], 17, true),

('Sanvello', 'Clinically validated app for stress, anxiety, and depression with mood tracking and CBT tools.', 'app', 'https://www.sanvello.com', 'Mental Health Apps', ARRAY['all'], ARRAY['anxiety', 'depression', 'mood tracking', 'CBT'], 18, true),

('Happify', 'Science-based activities and games to reduce stress and build resilience.', 'app', 'https://www.happify.com', 'Mental Health Apps', ARRAY['all'], ARRAY['stress reduction', 'resilience', 'positive psychology'], 19, true),

('Shine', 'Self-care app with daily motivational messages, meditation, and mental health support for women.', 'app', 'https://www.theshineapp.com', 'Mental Health Apps', ARRAY['all'], ARRAY['self-care', 'motivation', 'women'], 20, true),

-- Support Communities (26-30)
('NAMI (National Alliance on Mental Illness)', 'Support groups, education programs, and advocacy for individuals and families affected by mental illness.', 'support_group', 'https://www.nami.org', 'Support Community', ARRAY['all'], ARRAY['mental illness', 'support group', 'education'], 21, true),

('Anxiety and Depression Association of America', 'Resources, support groups, and information about anxiety and depression disorders.', 'support_group', 'https://adaa.org', 'Support Community', ARRAY['all'], ARRAY['anxiety', 'depression', 'support'], 22, true),

('r/MentalHealth Reddit Community', 'Supportive online community for discussing mental health challenges and sharing experiences.', 'support_group', 'https://www.reddit.com/r/mentalhealth', 'Support Community', ARRAY['all'], ARRAY['online community', 'peer support'], 23, true),

-- Educational Resources (31-35)
('Mental Health First Aid', 'Learn how to help someone developing a mental health problem or experiencing a crisis.', 'article', 'https://www.mentalhealthfirstaid.org', 'Educational', ARRAY['all'], ARRAY['education', 'first aid', 'training'], 24, true),

('HelpGuide.org', 'Evidence-based mental health and wellness resources, including articles on depression, anxiety, stress.', 'article', 'https://www.helpguide.org', 'Educational', ARRAY['all'], ARRAY['resources', 'education', 'wellness'], 25, true),

('Mind (UK Mental Health Charity)', 'Comprehensive information and support for mental health challenges, including pregnancy-related issues.', 'article', 'https://www.mind.org.uk', 'Educational', ARRAY['all'], ARRAY['mental health info', 'UK', 'comprehensive'], 26, true),

-- Women-Specific Resources (36-40)
('Women''s Mental Health Consortium', 'Research and resources focused on women''s unique mental health needs across the lifespan.', 'article', 'https://womensmentalhealthconsortium.org', 'Women''s Health', ARRAY['all'], ARRAY['women', 'research', 'resources'], 27, true),

('Office on Women''s Health', 'Government resource for women''s mental health information, including perinatal mood disorders.', 'article', 'https://www.womenshealth.gov/mental-health', 'Women''s Health', ARRAY['all'], ARRAY['government', 'women''s health', 'reliable'], 28, true),

-- Teen & Young Adult Resources (41-43)
('Teen Line', 'Confidential hotline for teenagers, operated by trained teen counselors. Call 310-855-4566 or text TEEN to 839863.', 'helpline', 'Call: 310-855-4566 or Text: TEEN to 839863', 'Youth Support', ARRAY['all'], ARRAY['teens', 'youth', 'peer support'], 29, true),

('JED Foundation', 'Mental health resources and suicide prevention for teens and young adults.', 'article', 'https://jedfoundation.org', 'Youth Support', ARRAY['all'], ARRAY['teens', 'young adults', 'suicide prevention'], 30, true),

-- Mindfulness & Meditation (44-47)
('Insight Timer', 'Free meditation app with 100,000+ guided meditations, music tracks, and talks from mindfulness experts.', 'app', 'https://insighttimer.com', 'Meditation & Mindfulness', ARRAY['all'], ARRAY['meditation', 'free', 'mindfulness'], 31, true),

('Smiling Mind', 'Free mindfulness meditation app developed by psychologists and educators, great for beginners.', 'app', 'https://www.smilingmind.com.au', 'Meditation & Mindfulness', ARRAY['all'], ARRAY['meditation', 'free', 'beginner-friendly'], 32, true),

-- Pregnancy-Specific Mental Health (48-52)
('Expecting Mindfully', 'Mindfulness-based program specifically designed for pregnant women to reduce stress and anxiety.', 'article', 'https://expectingmindfully.com', 'Maternal Support', ARRAY['pregnant'], ARRAY['pregnancy', 'mindfulness', 'stress reduction'], 33, true),

('Calm Pregnancy & Birth App', 'Meditation and hypnobirthing app designed for pregnancy, birth preparation, and postpartum recovery.', 'app', 'https://www.expectful.com', 'Maternal Support', ARRAY['pregnant', 'postpartum'], ARRAY['pregnancy', 'birth prep', 'meditation'], 34, true),

('Pregnancy Wellness Guide', 'Comprehensive mental wellness tips for each trimester, managing anxiety, and preparing for motherhood.', 'article', 'In-app resource', 'Maternal Support', ARRAY['pregnant'], ARRAY['pregnancy', 'trimester guide', 'wellness'], 35, true),

-- Sleep & Relaxation (53-55)
('Sleep Foundation', 'Evidence-based information about sleep health, including pregnancy-related sleep issues.', 'article', 'https://www.sleepfoundation.org', 'Sleep & Wellness', ARRAY['all'], ARRAY['sleep', 'insomnia', 'rest'], 36, true),

('Pzizz', 'Sleep and power nap app using psychoacoustic principles to help you fall asleep faster.', 'app', 'https://pzizz.com', 'Sleep & Wellness', ARRAY['all'], ARRAY['sleep', 'naps', 'rest'], 37, true);

-- Create view for active resources by category
CREATE OR REPLACE VIEW active_resources_by_category AS
SELECT 
    category,
    COUNT(*) as resource_count,
    json_agg(
        json_build_object(
            'id', id,
            'title', title,
            'description', description,
            'resource_type', resource_type,
            'contact_info', contact_info,
            'tags', tags,
            'target_audience', target_audience
        ) ORDER BY sort_order
    ) as resources
FROM mental_health_resources
WHERE is_active = true
GROUP BY category
ORDER BY MIN(sort_order);

-- Create function to get resources by tags
CREATE OR REPLACE FUNCTION get_resources_by_tags(search_tags TEXT[])
RETURNS TABLE (
    id UUID,
    title VARCHAR,
    description TEXT,
    resource_type VARCHAR,
    contact_info TEXT,
    category VARCHAR,
    tags TEXT[],
    relevance_score INTEGER
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        r.id,
        r.title,
        r.description,
        r.resource_type,
        r.contact_info,
        r.category,
        r.tags,
        (SELECT COUNT(*) FROM unnest(r.tags) tag WHERE tag = ANY(search_tags))::INTEGER as relevance_score
    FROM mental_health_resources r
    WHERE r.is_active = true
      AND r.tags && search_tags  -- Array overlap operator
    ORDER BY relevance_score DESC, r.sort_order;
END;
$$ LANGUAGE plpgsql;

-- Create function to get resources by user needs
CREATE OR REPLACE FUNCTION get_personalized_resources(
    p_user_id UUID,
    p_limit INTEGER DEFAULT 10
)
RETURNS TABLE (
    id UUID,
    title VARCHAR,
    description TEXT,
    resource_type VARCHAR,
    contact_info TEXT,
    category VARCHAR,
    relevance TEXT
) AS $$
DECLARE
    user_mood_tags TEXT[];
    is_pregnant BOOLEAN;
BEGIN
    -- Get user's recent mood patterns to suggest relevant resources
    SELECT array_agg(DISTINCT mood) INTO user_mood_tags
    FROM mood_logs
    WHERE user_id = p_user_id
      AND log_date >= CURRENT_DATE - 7
    LIMIT 5;

    -- Check if user is pregnant
    SELECT EXISTS(
        SELECT 1 FROM pregnancy_profiles 
        WHERE user_id = p_user_id AND is_active = true
    ) INTO is_pregnant;

    -- Return personalized resources
    RETURN QUERY
    SELECT 
        r.id,
        r.title,
        r.description,
        r.resource_type,
        r.contact_info,
        r.category,
        CASE 
            WHEN r.tags && user_mood_tags THEN 'Matches your recent moods'
            WHEN is_pregnant AND 'pregnant' = ANY(r.target_audience) THEN 'For expecting mothers'
            WHEN r.category = 'Emergency Support' THEN 'Always available support'
            ELSE 'General mental health support'
        END as relevance
    FROM mental_health_resources r
    WHERE r.is_active = true
      AND (
          r.tags && user_mood_tags 
          OR r.category = 'Emergency Support'
          OR (is_pregnant AND 'pregnant' = ANY(r.target_audience))
          OR 'all' = ANY(r.target_audience)
      )
    ORDER BY 
        CASE 
            WHEN r.category = 'Emergency Support' THEN 1
            WHEN r.tags && user_mood_tags THEN 2
            WHEN is_pregnant AND 'pregnant' = ANY(r.target_audience) THEN 3
            ELSE 4
        END,
        r.sort_order
    LIMIT p_limit;
END;
$$ LANGUAGE plpgsql;

-- Add RLS policies for admin management (optional - for future admin panel)
-- This allows admins to add/edit resources dynamically
CREATE TABLE IF NOT EXISTS admin_users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    is_admin BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Policy to allow admins to insert/update resources
DROP POLICY IF EXISTS "Admins can manage resources" ON mental_health_resources;
CREATE POLICY "Admins can manage resources" 
    ON mental_health_resources 
    FOR ALL 
    USING (
        EXISTS (
            SELECT 1 FROM admin_users 
            WHERE user_id = auth.uid() AND is_admin = true
        )
    );

-- Verification queries
-- SELECT category, COUNT(*) as count FROM mental_health_resources WHERE is_active = true GROUP BY category ORDER BY count DESC;
-- SELECT * FROM get_resources_by_tags(ARRAY['anxiety', 'depression']);
-- SELECT * FROM active_resources_by_category;
