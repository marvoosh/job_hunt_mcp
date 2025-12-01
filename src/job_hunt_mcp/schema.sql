-- Applications table
CREATE TABLE IF NOT EXISTS applications (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    company TEXT NOT NULL,
    position TEXT NOT NULL,
    job_url TEXT,
    location TEXT,
    job_type TEXT CHECK(job_type IN ('full-time', 'part-time', 'contract', 'internship')),
    salary_range TEXT,
    status TEXT DEFAULT 'applied' CHECK(status IN ('saved', 'applied', 'screening', 'interview', 'offer', 'rejected', 'accepted', 'withdrawn')),
    applied_date DATE NOT NULL,
    source TEXT,  -- e.g., 'LinkedIn', 'Indeed', 'Company Website', 'Referral'
    resume_version TEXT,
    cover_letter_sent BOOLEAN DEFAULT 0,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Interviews table
CREATE TABLE IF NOT EXISTS interviews (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    application_id INTEGER NOT NULL,
    interview_date DATETIME NOT NULL,
    interview_type TEXT CHECK(interview_type IN ('phone', 'video', 'onsite', 'technical', 'behavioral', 'panel')),
    interviewer_name TEXT,
    interviewer_title TEXT,
    duration_minutes INTEGER,
    notes TEXT,
    preparation_notes TEXT,
    outcome TEXT CHECK(outcome IN ('pending', 'passed', 'failed', 'no-show')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (application_id) REFERENCES applications(id) ON DELETE CASCADE
);

-- Interactions table (emails, calls, follow-ups)
CREATE TABLE IF NOT EXISTS interactions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    application_id INTEGER NOT NULL,
    interaction_date DATE NOT NULL,
    interaction_type TEXT CHECK(interaction_type IN ('email', 'phone', 'message', 'networking', 'follow-up')),
    direction TEXT CHECK(direction IN ('sent', 'received')),
    contact_person TEXT,
    subject TEXT,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (application_id) REFERENCES applications(id) ON DELETE CASCADE
);

-- Reminders table
CREATE TABLE IF NOT EXISTS reminders (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    application_id INTEGER NOT NULL,
    reminder_date DATE NOT NULL,
    reminder_type TEXT CHECK(reminder_type IN ('follow-up', 'interview-prep', 'deadline', 'other')),
    message TEXT NOT NULL,
    completed BOOLEAN DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (application_id) REFERENCES applications(id) ON DELETE CASCADE
);

-- Skills/Requirements extracted from job postings
CREATE TABLE IF NOT EXISTS job_requirements (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    application_id INTEGER NOT NULL,
    requirement_type TEXT CHECK(requirement_type IN ('required', 'preferred', 'nice-to-have')),
    skill_name TEXT NOT NULL,
    category TEXT,  -- e.g., 'programming', 'soft-skill', 'tool', 'framework'
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (application_id) REFERENCES applications(id) ON DELETE CASCADE
);

-- Indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_applications_status ON applications(status);
CREATE INDEX IF NOT EXISTS idx_applications_company ON applications(company);
CREATE INDEX IF NOT EXISTS idx_applications_applied_date ON applications(applied_date);
CREATE INDEX IF NOT EXISTS idx_interviews_application_id ON interviews(application_id);
CREATE INDEX IF NOT EXISTS idx_interviews_date ON interviews(interview_date);
CREATE INDEX IF NOT EXISTS idx_interactions_application_id ON interactions(application_id);
CREATE INDEX IF NOT EXISTS idx_reminders_date ON reminders(reminder_date);
CREATE INDEX IF NOT EXISTS idx_reminders_completed ON reminders(completed);
CREATE INDEX IF NOT EXISTS idx_job_requirements_application_id ON job_requirements(application_id);
