using Novelity.Cards;
using System;
using System.Configuration;
using System.Data;
using System.Drawing;
using System.IO;
using System.Windows.Forms;

namespace Novelity
{
    public partial class Books : Form
    {
        private DataTable cachedBooks = null;
        private int gap = 20; // gap between cards

        public Books()
        {
            InitializeComponent();

            booksPanel.AutoScroll = true;
            booksPanel.WrapContents = true;
            booksPanel.FlowDirection = FlowDirection.LeftToRight;

            LoadBooks();
        }

        private void LoadBooks()
        {
            try
            {
                string query = @"
                    SELECT 
                        b.BookID,
                        b.Title,
                        b.Author,
                        STRING_AGG(g.GenreName, ', ') AS Genres,
                        b.CoverImageFileName
                    FROM Books b
                    LEFT JOIN BookGenres bg ON b.BookID = bg.BookID
                    LEFT JOIN Genres g ON bg.GenreID = g.GenreID
                    WHERE b.IsDeleted = 0
                    GROUP BY b.BookID, b.Title, b.Author, b.CoverImageFileName
                    ORDER BY b.BookID DESC;";

                cachedBooks = DatabaseHelper.ExecuteQuery(query);

                booksPanel.SuspendLayout();
                booksPanel.Controls.Clear();

                foreach (DataRow row in cachedBooks.Rows)
                {
                    BookCard card = new BookCard
                    {
                        BookID = Convert.ToInt32(row["BookID"]),
                        Title = row["Title"].ToString(),
                        Author = row["Author"].ToString(),
                        Genres = row["Genres"]?.ToString(),
                        CoverFileName = row["CoverImageFileName"] == DBNull.Value ? null : row["CoverImageFileName"].ToString()
                    };

                    // Keep card size from designer, just add spacing
                    card.Margin = new Padding(0, 0, gap, gap);

                    booksPanel.Controls.Add(card);
                }

                booksPanel.ResumeLayout();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Error loading books: " + ex.Message, "Error");
            }
        }
    }
}
