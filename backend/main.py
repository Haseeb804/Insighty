from fastapi import FastAPI, HTTPException, Depends, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from pydantic import BaseModel, EmailStr
from typing import List, Optional, Dict, Any
from datetime import datetime, timedelta
import pyodbc
import firebase_admin
from firebase_admin import credentials, auth
import json
import os
from dotenv import load_dotenv
import logging

# Load environment variables
load_dotenv()

# Initialize logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Initialize Firebase Admin SDK

# FastAPI app initialization
app = FastAPI(
    title="Feedback & Review App API",
    description="API for student and company feedback platform",
    version="1.0.0"
)

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Security
security = HTTPBearer()

# Database connection
def get_db_connection():
    try:
        conn = pyodbc.connect(
            "DRIVER={ODBC Driver 17 for SQL Server};"
            "SERVER=DESKTOP-8BL3MIG\\SQLEXPRESS;"
            "DATABASE=feedback;"
            "Trusted_Connection=yes;"
        )
        return conn
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Database connection failed: {str(e)}")

# Authentication dependency
async def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(security)):
    try:
        token = credentials.credentials
        decoded_token = auth.verify_id_token(token)
        return decoded_token
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid authentication token",
            headers={"WWW-Authenticate": "Bearer"},
        )

# Pydantic models
class UserRegistration(BaseModel):
    email: EmailStr
    display_name: str
    user_type: str  # 'student' or 'company'
    phone: Optional[str] = None
    profile_image_url: Optional[str] = None

class CompanyProfile(BaseModel):
    company_name: str
    company_description: Optional[str] = None
    industry: Optional[str] = None
    website_url: Optional[str] = None
    company_size: Optional[str] = None
    location: Optional[str] = None

class StudentProfile(BaseModel):
    student_id: Optional[str] = None
    university: Optional[str] = None
    major: Optional[str] = None
    graduation_year: Optional[int] = None
    gpa: Optional[float] = None
    skills: Optional[List[str]] = None

class FeedbackCreate(BaseModel):
    feedback_type: str  # 'student_to_company' or 'company_to_student'
    target_user_id: Optional[int] = None
    category_id: int
    title: str
    description: str
    rating: int  # 1-5
    is_anonymous: bool = False
    tags: Optional[List[str]] = None

class FeedbackReply(BaseModel):
    reply_text: str
    is_official_response: bool = False

class FeedbackReaction(BaseModel):
    reaction_type: str  # 'like', 'dislike', 'helpful'

# API Endpoints

@app.get("/")
async def root():
    return {"message": "Feedback & Review App API", "status": "active"}

# User Management Endpoints
@app.post("/api/users/register")
async def register_user(user_data: UserRegistration, current_user = Depends(get_current_user)):
    conn = get_db_connection()
    cursor = conn.cursor()
    
    try:
        firebase_uid = current_user['uid']
        
        # Check if user already exists
        cursor.execute("SELECT id FROM users WHERE firebase_uid = ?", firebase_uid)
        existing_user = cursor.fetchone()
        
        if existing_user:
            raise HTTPException(status_code=400, detail="User already registered")
        
        # Insert new user
        cursor.execute("""
            INSERT INTO users (firebase_uid, email, display_name, user_type, phone, profile_image_url)
            OUTPUT INSERTED.id
            VALUES (?, ?, ?, ?, ?, ?)
        """, firebase_uid, user_data.email, user_data.display_name, user_data.user_type, 
           user_data.phone, user_data.profile_image_url)
        
        user_id = cursor.fetchone()[0]
        conn.commit()
        
        return {"message": "User registered successfully", "user_id": user_id}
    
    except Exception as e:
        conn.rollback()
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        conn.close()

@app.get("/api/users/profile")
async def get_user_profile(current_user = Depends(get_current_user)):
    conn = get_db_connection()
    cursor = conn.cursor()
    
    try:
        firebase_uid = current_user['uid']
        
        # Get user data with company/student profile
        cursor.execute("""
            SELECT u.*, c.company_name, c.company_description, c.industry, c.website_url, 
                   c.company_size, c.location, s.student_id, s.university, s.major, 
                   s.graduation_year, s.gpa, s.skills
            FROM users u
            LEFT JOIN companies c ON u.id = c.user_id
            LEFT JOIN students s ON u.id = s.user_id
            WHERE u.firebase_uid = ?
        """, firebase_uid)
        
        user = cursor.fetchone()
        if not user:
            raise HTTPException(status_code=404, detail="User not found")
        
        # Convert to dictionary
        columns = [column[0] for column in cursor.description]
        user_dict = dict(zip(columns, user))
        
        return user_dict
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        conn.close()

@app.put("/api/users/company-profile")
async def update_company_profile(company_data: CompanyProfile, current_user = Depends(get_current_user)):
    conn = get_db_connection()
    cursor = conn.cursor()
    
    try:
        firebase_uid = current_user['uid']
        
        # Get user ID
        cursor.execute("SELECT id FROM users WHERE firebase_uid = ?", firebase_uid)
        user = cursor.fetchone()
        if not user:
            raise HTTPException(status_code=404, detail="User not found")
        
        user_id = user[0]
        
        # Update or insert company profile
        cursor.execute("""
            MERGE companies AS target
            USING (SELECT ? AS user_id) AS source
            ON target.user_id = source.user_id
            WHEN MATCHED THEN
                UPDATE SET company_name = ?, company_description = ?, industry = ?, 
                          website_url = ?, company_size = ?, location = ?, updated_at = GETDATE()
            WHEN NOT MATCHED THEN
                INSERT (user_id, company_name, company_description, industry, website_url, company_size, location)
                VALUES (?, ?, ?, ?, ?, ?, ?);
        """, user_id, company_data.company_name, company_data.company_description, 
           company_data.industry, company_data.website_url, company_data.company_size, 
           company_data.location, user_id, company_data.company_name, 
           company_data.company_description, company_data.industry, 
           company_data.website_url, company_data.company_size, company_data.location)
        
        conn.commit()
        return {"message": "Company profile updated successfully"}
    
    except Exception as e:
        conn.rollback()
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        conn.close()

@app.put("/api/users/student-profile")
async def update_student_profile(student_data: StudentProfile, current_user = Depends(get_current_user)):
    conn = get_db_connection()
    cursor = conn.cursor()
    
    try:
        firebase_uid = current_user['uid']
        
        # Get user ID
        cursor.execute("SELECT id FROM users WHERE firebase_uid = ?", firebase_uid)
        user = cursor.fetchone()
        if not user:
            raise HTTPException(status_code=404, detail="User not found")
        
        user_id = user[0]
        skills_json = json.dumps(student_data.skills) if student_data.skills else None
        
        # Update or insert student profile
        cursor.execute("""
            MERGE students AS target
            USING (SELECT ? AS user_id) AS source
            ON target.user_id = source.user_id
            WHEN MATCHED THEN
                UPDATE SET student_id = ?, university = ?, major = ?, graduation_year = ?, 
                          gpa = ?, skills = ?, updated_at = GETDATE()
            WHEN NOT MATCHED THEN
                INSERT (user_id, student_id, university, major, graduation_year, gpa, skills)
                VALUES (?, ?, ?, ?, ?, ?, ?);
        """, user_id, student_data.student_id, student_data.university, student_data.major,
           student_data.graduation_year, student_data.gpa, skills_json, user_id,
           student_data.student_id, student_data.university, student_data.major,
           student_data.graduation_year, student_data.gpa, skills_json)
        
        conn.commit()
        return {"message": "Student profile updated successfully"}
    
    except Exception as e:
        conn.rollback()
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        conn.close()

# Feedback Endpoints
@app.post("/api/feedback")
async def create_feedback(feedback_data: FeedbackCreate, current_user = Depends(get_current_user)):
    conn = get_db_connection()
    cursor = conn.cursor()
    
    try:
        firebase_uid = current_user['uid']
        
        # Insert feedback with approved status
        cursor.execute("""
            INSERT INTO feedback (firebase_uid, feedback_type, target_user_id, category_id, 
                                title, description, rating, is_anonymous, status)
            OUTPUT INSERTED.id
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'approved')
        """, firebase_uid, feedback_data.feedback_type, feedback_data.target_user_id,
           feedback_data.category_id, feedback_data.title, feedback_data.description,
           feedback_data.rating, feedback_data.is_anonymous)
        
        feedback_id = cursor.fetchone()[0]
        
        # Add tags if provided
        if feedback_data.tags:
            for tag_name in feedback_data.tags:
                # Insert tag if it doesn't exist
                cursor.execute("""
                    IF NOT EXISTS (SELECT 1 FROM feedback_tags WHERE tag_name = ?)
                    INSERT INTO feedback_tags (tag_name) VALUES (?)
                """, tag_name, tag_name)
                
                # Link feedback to tag
                cursor.execute("""
                    INSERT INTO feedback_tag_relations (feedback_id, tag_id)
                    SELECT ?, id FROM feedback_tags WHERE tag_name = ?
                """, feedback_id, tag_name)
        
        conn.commit()
        return {"message": "Feedback created successfully", "feedback_id": feedback_id}
    
    except Exception as e:
        conn.rollback()
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        conn.close()

@app.get("/api/feedback")
async def get_feedback(
    limit: int = 10,
    offset: int = 0,
    category_id: Optional[int] = None,
    rating: Optional[int] = None,
    current_user = Depends(get_current_user)
):
    conn = get_db_connection()
    cursor = conn.cursor()
    
    try:
        # Build query with filters
        base_query = """
            SELECT f.*, fc.category_name, u.display_name, u.user_type,
                   (SELECT COUNT(*) FROM feedback_reactions fr WHERE fr.feedback_id = f.id AND fr.reaction_type = 'like') as likes,
                   (SELECT COUNT(*) FROM feedback_reactions fr WHERE fr.feedback_id = f.id AND fr.reaction_type = 'dislike') as dislikes,
                   (SELECT COUNT(*) FROM feedback_replies fr WHERE fr.feedback_id = f.id) as reply_count
            FROM feedback f
            JOIN feedback_categories fc ON f.category_id = fc.id
            LEFT JOIN users u ON f.firebase_uid = u.firebase_uid
            WHERE f.status = 'approved'
        """
        
        params = []
        if category_id:
            base_query += " AND f.category_id = ?"
            params.append(category_id)
        if rating:
            base_query += " AND f.rating = ?"
            params.append(rating)
        
        base_query += " ORDER BY f.created_at DESC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY"
        params.extend([offset, limit])
        
        cursor.execute(base_query, params)
        feedback_list = cursor.fetchall()
        
        # Convert to list of dictionaries
        columns = [column[0] for column in cursor.description]
        feedback_data = [dict(zip(columns, row)) for row in feedback_list]
        
        return {"feedback": feedback_data}
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        conn.close()

@app.get("/api/feedback/{feedback_id}")
async def get_feedback_detail(feedback_id: int, current_user = Depends(get_current_user)):
    conn = get_db_connection()
    cursor = conn.cursor()
    
    try:
        # Get feedback details
        cursor.execute("""
            SELECT f.*, fc.category_name, u.display_name, u.user_type,
                   (SELECT COUNT(*) FROM feedback_reactions fr WHERE fr.feedback_id = f.id AND fr.reaction_type = 'like') as likes,
                   (SELECT COUNT(*) FROM feedback_reactions fr WHERE fr.feedback_id = f.id AND fr.reaction_type = 'dislike') as dislikes
            FROM feedback f
            JOIN feedback_categories fc ON f.category_id = fc.id
            LEFT JOIN users u ON f.firebase_uid = u.firebase_uid
            WHERE f.id = ?
        """, feedback_id)
        
        feedback = cursor.fetchone()
        if not feedback:
            raise HTTPException(status_code=404, detail="Feedback not found")
        
        columns = [column[0] for column in cursor.description]
        feedback_data = dict(zip(columns, feedback))
        
        # Get replies
        cursor.execute("""
            SELECT fr.*, u.display_name, u.user_type
            FROM feedback_replies fr
            LEFT JOIN users u ON fr.firebase_uid = u.firebase_uid
            WHERE fr.feedback_id = ?
            ORDER BY fr.created_at ASC
        """, feedback_id)
        
        replies = cursor.fetchall()
        reply_columns = [column[0] for column in cursor.description]
        feedback_data['replies'] = [dict(zip(reply_columns, row)) for row in replies]
        
        # Get tags
        cursor.execute("""
            SELECT ft.tag_name
            FROM feedback_tag_relations ftr
            JOIN feedback_tags ft ON ftr.tag_id = ft.id
            WHERE ftr.feedback_id = ?
        """, feedback_id)
        
        tags = [row[0] for row in cursor.fetchall()]
        feedback_data['tags'] = tags
        
        return feedback_data
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        conn.close()

@app.post("/api/feedback/{feedback_id}/reply")
async def create_feedback_reply(
    feedback_id: int, 
    reply_data: FeedbackReply, 
    current_user = Depends(get_current_user)
):
    conn = get_db_connection()
    cursor = conn.cursor()
    
    try:
        firebase_uid = current_user['uid']
        
        # Check if feedback exists
        cursor.execute("SELECT id FROM feedback WHERE id = ?", feedback_id)
        if not cursor.fetchone():
            raise HTTPException(status_code=404, detail="Feedback not found")
        
        # Insert reply
        cursor.execute("""
            INSERT INTO feedback_replies (feedback_id, firebase_uid, reply_text, is_official_response)
            VALUES (?, ?, ?, ?)
        """, feedback_id, firebase_uid, reply_data.reply_text, reply_data.is_official_response)
        
        conn.commit()
        return {"message": "Reply created successfully"}
    
    except Exception as e:
        conn.rollback()
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        conn.close()

@app.post("/api/feedback/{feedback_id}/react")
async def create_feedback_reaction(
    feedback_id: int, 
    reaction_data: FeedbackReaction, 
    current_user = Depends(get_current_user)
):
    conn = get_db_connection()
    cursor = conn.cursor()
    
    try:
        firebase_uid = current_user['uid']
        
        # Check if feedback exists
        cursor.execute("SELECT id FROM feedback WHERE id = ?", feedback_id)
        if not cursor.fetchone():
            raise HTTPException(status_code=404, detail="Feedback not found")
        
        # Insert or update reaction (using MERGE for upsert)
        cursor.execute("""
            MERGE feedback_reactions AS target
            USING (SELECT ? AS feedback_id, ? AS firebase_uid, ? AS reaction_type) AS source
            ON target.feedback_id = source.feedback_id 
               AND target.firebase_uid = source.firebase_uid 
               AND target.reaction_type = source.reaction_type
            WHEN NOT MATCHED THEN
                INSERT (feedback_id, firebase_uid, reaction_type)
                VALUES (source.feedback_id, source.firebase_uid, source.reaction_type);
        """, feedback_id, firebase_uid, reaction_data.reaction_type)
        
        conn.commit()
        return {"message": "Reaction updated successfully"}
    
    except Exception as e:
        conn.rollback()
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        conn.close()

@app.delete("/api/feedback/{feedback_id}/react/{reaction_type}")
async def remove_feedback_reaction(
    feedback_id: int, 
    reaction_type: str, 
    current_user = Depends(get_current_user)
):
    conn = get_db_connection()
    cursor = conn.cursor()
    
    try:
        firebase_uid = current_user['uid']
        
        cursor.execute("""
            DELETE FROM feedback_reactions 
            WHERE feedback_id = ? AND firebase_uid = ? AND reaction_type = ?
        """, feedback_id, firebase_uid, reaction_type)
        
        conn.commit()
        return {"message": "Reaction removed successfully"}
    
    except Exception as e:
        conn.rollback()
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        conn.close()

# Categories Endpoints
@app.get("/api/categories")
async def get_feedback_categories():
    conn = get_db_connection()
    cursor = conn.cursor()
    
    try:
        cursor.execute("SELECT * FROM feedback_categories WHERE is_active = 1 ORDER BY category_name")
        categories = cursor.fetchall()
        
        columns = [column[0] for column in cursor.description]
        return {"categories": [dict(zip(columns, row)) for row in categories]}
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        conn.close()

@app.get("/api/tags")
async def get_feedback_tags():
    conn = get_db_connection()
    cursor = conn.cursor()
    
    try:
        cursor.execute("SELECT * FROM feedback_tags ORDER BY tag_name")
        tags = cursor.fetchall()
        
        columns = [column[0] for column in cursor.description]
        return {"tags": [dict(zip(columns, row)) for row in tags]}
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        conn.close()

# Analytics Endpoints
@app.get("/api/analytics/dashboard")
async def get_dashboard_analytics(current_user = Depends(get_current_user)):
    conn = get_db_connection()
    cursor = conn.cursor()
    
    try:
        analytics_data = {}
        
        # Total feedback count
        cursor.execute("SELECT COUNT(*) FROM feedback WHERE status = 'approved'")
        result = cursor.fetchone()
        analytics_data['total_feedback'] = result[0] if result else 0
        
        # Feedback by rating
        cursor.execute("""
            SELECT rating, COUNT(*) as count 
            FROM feedback 
            WHERE status = 'approved' 
            GROUP BY rating 
            ORDER BY rating
        """)
        rating_data = cursor.fetchall()
        analytics_data['feedback_by_rating'] = [{"rating": row[0], "count": row[1]} for row in rating_data]
        
        # Feedback by category
        cursor.execute("""
            SELECT fc.category_name, COUNT(*) as count
            FROM feedback f
            JOIN feedback_categories fc ON f.category_id = fc.id
            WHERE f.status = 'approved'
            GROUP BY fc.category_name
            ORDER BY count DESC
        """)
        category_data = cursor.fetchall()
        analytics_data['feedback_by_category'] = [{"category": row[0], "count": row[1]} for row in category_data]
        
        # Recent trends (last 7 days)
        cursor.execute("""
            SELECT CAST(created_at AS DATE) as date, COUNT(*) as count
            FROM feedback
            WHERE status = 'approved' AND created_at >= DATEADD(day, -7, GETDATE())
            GROUP BY CAST(created_at AS DATE)
            ORDER BY date
        """)
        trend_data = cursor.fetchall()
        analytics_data['recent_trends'] = [{"date": row[0].isoformat(), "count": row[1]} for row in trend_data]
        
        # Average rating
        cursor.execute("SELECT AVG(CAST(rating AS FLOAT)) FROM feedback WHERE status = 'approved'")
        avg_result = cursor.fetchone()
        avg_rating = avg_result[0] if avg_result and avg_result[0] is not None else 0
        analytics_data['average_rating'] = round(float(avg_rating), 2)
        
        # User statistics
        cursor.execute("SELECT user_type, COUNT(*) FROM users GROUP BY user_type")
        user_stats = cursor.fetchall()
        analytics_data['user_statistics'] = [{"user_type": row[0], "count": row[1]} for row in user_stats]
        
        # Most active users (top 5)
        cursor.execute("""
            SELECT TOP 5 u.display_name, COUNT(*) as feedback_count
            FROM feedback f
            JOIN users u ON f.firebase_uid = u.firebase_uid
            WHERE f.status = 'approved'
            GROUP BY u.display_name, f.firebase_uid
            ORDER BY feedback_count DESC
        """)
        active_users = cursor.fetchall()
        analytics_data['most_active_users'] = [{"name": row[0], "count": row[1]} for row in active_users]
        
        return analytics_data
    
    except Exception as e:
        logger.error(f"Dashboard analytics error: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        conn.close()

@app.get("/api/analytics/user-feedback")
async def get_user_feedback_analytics(current_user = Depends(get_current_user)):
    conn = get_db_connection()
    cursor = conn.cursor()
    
    try:
        firebase_uid = current_user['uid']
        user_analytics = {}
        
        # User's feedback count
        cursor.execute("SELECT COUNT(*) FROM feedback WHERE firebase_uid = ? AND status = 'approved'", firebase_uid)
        result = cursor.fetchone()
        user_analytics['total_feedback_given'] = result[0] if result else 0
        
        # User's average rating given
        cursor.execute("SELECT AVG(CAST(rating AS FLOAT)) FROM feedback WHERE firebase_uid = ? AND status = 'approved'", firebase_uid)
        avg_result = cursor.fetchone()
        avg_rating = avg_result[0] if avg_result and avg_result[0] is not None else 0
        user_analytics['average_rating_given'] = round(float(avg_rating), 2)
        
        # User's feedback by category
        cursor.execute("""
            SELECT fc.category_name, COUNT(*) as count
            FROM feedback f
            JOIN feedback_categories fc ON f.category_id = fc.id
            WHERE f.firebase_uid = ? AND f.status = 'approved'
            GROUP BY fc.category_name
            ORDER BY count DESC
        """, firebase_uid)
        category_data = cursor.fetchall()
        user_analytics['feedback_by_category'] = [{"category": row[0], "count": row[1]} for row in category_data]
        
        # Get user ID first, then check feedback received
        cursor.execute("SELECT id FROM users WHERE firebase_uid = ?", firebase_uid)
        user_result = cursor.fetchone()
        
        if user_result:
            user_id = user_result[0]
            cursor.execute("SELECT COUNT(*) FROM feedback WHERE target_user_id = ? AND status = 'approved'", user_id)
            received_result = cursor.fetchone()
            user_analytics['feedback_received'] = received_result[0] if received_result else 0
        else:
            user_analytics['feedback_received'] = 0
        
        return user_analytics
    
    except Exception as e:
        logger.error(f"User analytics error: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        conn.close()

# Search Endpoints
@app.get("/api/search/feedback")
async def search_feedback(
    q: str,
    limit: int = 10,
    offset: int = 0,
    current_user = Depends(get_current_user)
):
    conn = get_db_connection()
    cursor = conn.cursor()
    
    try:
        # Search in title and description
        search_query = f"%{q}%"
        
        cursor.execute("""
            SELECT f.*, fc.category_name, u.display_name, u.user_type,
                   (SELECT COUNT(*) FROM feedback_reactions fr WHERE fr.feedback_id = f.id AND fr.reaction_type = 'like') as likes,
                   (SELECT COUNT(*) FROM feedback_reactions fr WHERE fr.feedback_id = f.id AND fr.reaction_type = 'dislike') as dislikes
            FROM feedback f
            JOIN feedback_categories fc ON f.category_id = fc.id
            LEFT JOIN users u ON f.firebase_uid = u.firebase_uid
            WHERE f.status = 'approved' 
            AND (f.title LIKE ? OR f.description LIKE ?)
            ORDER BY f.created_at DESC 
            OFFSET ? ROWS FETCH NEXT ? ROWS ONLY
        """, search_query, search_query, offset, limit)
        
        results = cursor.fetchall()
        columns = [column[0] for column in cursor.description]
        
        return {"results": [dict(zip(columns, row)) for row in results]}
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        conn.close()

@app.get("/api/users/search")
async def search_users(
    q: str,
    user_type: Optional[str] = None,
    limit: int = 10,
    current_user = Depends(get_current_user)
):
    conn = get_db_connection()
    cursor = conn.cursor()
    
    try:
        search_query = f"%{q}%"
        base_query = """
            SELECT u.id, u.display_name, u.user_type, u.email, 
                   c.company_name, s.university, s.major
            FROM users u
            LEFT JOIN companies c ON u.id = c.user_id
            LEFT JOIN students s ON u.id = s.user_id
            WHERE u.is_active = 1 
            AND (u.display_name LIKE ? OR u.email LIKE ? OR c.company_name LIKE ? OR s.university LIKE ?)
        """
        
        params = [search_query, search_query, search_query, search_query]
        
        if user_type:
            base_query += " AND u.user_type = ?"
            params.append(user_type)
        
        base_query += " ORDER BY u.display_name OFFSET 0 ROWS FETCH NEXT ? ROWS ONLY"
        params.append(limit)
        
        cursor.execute(base_query, params)
        results = cursor.fetchall()
        columns = [column[0] for column in cursor.description]
        
        return {"users": [dict(zip(columns, row)) for row in results]}
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        conn.close()

# Reports and Moderation
@app.post("/api/feedback/{feedback_id}/report")
async def report_feedback(
    feedback_id: int,
    report_reason: str,
    report_description: Optional[str] = None,
    current_user = Depends(get_current_user)
):
    conn = get_db_connection()
    cursor = conn.cursor()
    
    try:
        firebase_uid = current_user['uid']
        
        # Check if feedback exists
        cursor.execute("SELECT id FROM feedback WHERE id = ?", feedback_id)
        if not cursor.fetchone():
            raise HTTPException(status_code=404, detail="Feedback not found")
        
        # Insert report
        cursor.execute("""
            INSERT INTO reports (feedback_id, reported_by_uid, report_reason, report_description)
            VALUES (?, ?, ?, ?)
        """, feedback_id, firebase_uid, report_reason, report_description)
        
        conn.commit()
        return {"message": "Report submitted successfully"}
    
    except Exception as e:
        conn.rollback()
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        conn.close()

# Health check endpoint
@app.get("/health")
async def health_check():
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("SELECT 1")
        conn.close()
        return {"status": "healthy", "database": "connected"}
    except Exception as e:
        return {"status": "unhealthy", "database": "disconnected", "error": str(e)}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)