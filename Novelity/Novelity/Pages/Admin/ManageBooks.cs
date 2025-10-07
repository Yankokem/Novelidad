using Novelity.Cards;
using Novelity.Modals;
using System;
using System.Configuration;
using System.Data;
using System.IO;
using System.Windows.Forms;

namespace Novelity.Pages.Admin
{
    public partial class ManageBooks : Form
    {
        private int currentPage = 1;
        private int pageSize = 4;
        private int totalPages = 1;
        private DataTable cachedBooks = null;

        public ManageBooks()
        {
            InitializeComponent();
            booksSearchbar.TextChanged += booksSearchbar_TextChanged;
            LoadBooks();
        }

        private void createBookModalBtn_Click(object sender, EventArgs e)
        {
            CreateBook modal = new CreateBook();
            if (modal.ShowDialog() == DialogResult.OK)
            {
                currentPage = 1;
                cachedBooks = null;
                LoadBooks();
            }
        }

        // *** updated: clear cachedBooks so DB changes are picked up immediately
        public void RefreshBooks()
        {
            currentPage = 1;
            cachedBooks = null;
            LoadBooks();
        }

        private void booksSearchbar_TextChanged(object sender, EventArgs e)
        {
            currentPage = 1;
            LoadBooks();
        }

        private void LoadBooks()
        {
            try
            {
                if (cachedBooks == null)
                {
                    string query = @"
                        SELECT 
                            b.BookID,
                            b.Title,
                            b.Author,
                            b.Publisher,
                            b.ReleaseDate,
                            b.Description,
                            b.TotalQuantity,
                            b.AvailableQuantity,
                            b.CoverImageFileName,
                            b.CreatedAt,
                            STRING_AGG(g.GenreName, ', ') AS Genres
                        FROM Books b
                        LEFT JOIN BookGenres bg ON b.BookID = bg.BookID
                        LEFT JOIN Genres g ON bg.GenreID = g.GenreID
                        WHERE b.IsDeleted = 0
                        GROUP BY b.BookID, b.Title, b.Author, b.Publisher, b.ReleaseDate, 
                                 b.Description, b.TotalQuantity, b.AvailableQuantity, 
                                 b.CoverImageFileName, b.CreatedAt
                        ORDER BY b.BookID DESC;";

                    cachedBooks = DatabaseHelper.ExecuteQuery(query);
                }

                string searchText = booksSearchbar.Text.Trim().ToLower();
                DataRow[] filteredRows = string.IsNullOrEmpty(searchText)
                    ? cachedBooks.Select()
                    : cachedBooks.Select($"Title LIKE '%{searchText}%' OR Author LIKE '%{searchText}%' OR Publisher LIKE '%{searchText}%' OR Genres LIKE '%{searchText}%'");

                DataTable filteredTable = filteredRows.Length > 0 ? filteredRows.CopyToDataTable() : cachedBooks.Clone();

                manageBooksPanel.Controls.Clear();

                if (filteredTable.Rows.Count == 0)
                {
                    totalPages = 1;
                    prevBtn.Enabled = false;
                    nextBtn.Enabled = false;
                    return;
                }

                totalPages = (int)Math.Ceiling(filteredTable.Rows.Count / (double)pageSize);
                if (currentPage > totalPages) currentPage = totalPages;

                int startIndex = (currentPage - 1) * pageSize;
                int endIndex = Math.Min(startIndex + pageSize, filteredTable.Rows.Count);

                for (int i = startIndex; i < endIndex; i++)
                {
                    DataRow row = filteredTable.Rows[i];
                    ManageBooksCard card = new ManageBooksCard
                    {
                        BookID = Convert.ToInt32(row["BookID"]),
                        Title = row["Title"].ToString(),
                        Author = row["Author"].ToString(),
                        Publisher = row["Publisher"].ToString(),
                        ReleaseDate = Convert.ToDateTime(row["ReleaseDate"]).ToString("MMMM dd, yyyy"),
                        Genres = row["Genres"]?.ToString(),
                        Quantity = $"{row["AvailableQuantity"]}/{row["TotalQuantity"]}",
                        Status = (Convert.ToInt32(row["AvailableQuantity"]) > 0) ? "Available" : "Out of Stock",
                        DateAdded = Convert.ToDateTime(row["CreatedAt"]).ToString("MMMM dd, yyyy"),
                        CoverFileName = row["CoverImageFileName"] == DBNull.Value ? null : row["CoverImageFileName"].ToString()
                    };

                    manageBooksPanel.Controls.Add(card);
                }

                prevBtn.Enabled = currentPage > 1;
                nextBtn.Enabled = currentPage < totalPages;
            }
            catch (Exception ex)
            {
                MessageBox.Show("Error loading books: " + ex.Message, "Error");
            }
        }

        private void prevBtn_Click(object sender, EventArgs e)
        {
            if (currentPage > 1)
            {
                currentPage--;
                LoadBooks();
            }
        }

        private void nextBtn_Click(object sender, EventArgs e)
        {
            if (currentPage < totalPages)
            {
                currentPage++;
                LoadBooks();
            }
        }

        private void manageBooksPanel_Paint(object sender, PaintEventArgs e)
        {

        }
    }
}
