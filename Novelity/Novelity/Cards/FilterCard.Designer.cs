namespace Novelity.Cards
{
    partial class FilterCard
    {
        /// <summary> 
        /// Required designer variable.
        /// </summary>
        private System.ComponentModel.IContainer components = null;

        /// <summary> 
        /// Clean up any resources being used.
        /// </summary>
        /// <param name="disposing">true if managed resources should be disposed; otherwise, false.</param>
        protected override void Dispose(bool disposing)
        {
            if (disposing && (components != null))
            {
                components.Dispose();
            }
            base.Dispose(disposing);
        }

        #region Component Designer generated code

        /// <summary> 
        /// Required method for Designer support - do not modify 
        /// the contents of this method with the code editor.
        /// </summary>
        private void InitializeComponent()
        {
            filterLbl = new Label();
            genreLbl = new Label();
            horrorCheckBox = new CheckBox();
            scifiCheckBox = new CheckBox();
            romanceCheckBox = new CheckBox();
            mysteryCheckBox = new CheckBox();
            adventureCheckBox = new CheckBox();
            fantasyCheckBox = new CheckBox();
            actionCheckBox = new CheckBox();
            mangaCheckBox = new CheckBox();
            SuspendLayout();
            // 
            // filterLbl
            // 
            filterLbl.AutoSize = true;
            filterLbl.Font = new Font("Poppins", 18F);
            filterLbl.ForeColor = Color.Transparent;
            filterLbl.Location = new Point(51, 41);
            filterLbl.Name = "filterLbl";
            filterLbl.Size = new Size(75, 42);
            filterLbl.TabIndex = 5;
            filterLbl.Text = "Filter";
            filterLbl.TextAlign = ContentAlignment.MiddleCenter;
            // 
            // genreLbl
            // 
            genreLbl.AutoSize = true;
            genreLbl.Font = new Font("Poppins", 14F);
            genreLbl.ForeColor = Color.Transparent;
            genreLbl.Location = new Point(51, 94);
            genreLbl.Name = "genreLbl";
            genreLbl.Size = new Size(73, 34);
            genreLbl.TabIndex = 6;
            genreLbl.Text = "Genre";
            genreLbl.TextAlign = ContentAlignment.MiddleCenter;
            // 
            // horrorCheckBox
            // 
            horrorCheckBox.AutoSize = true;
            horrorCheckBox.Font = new Font("Poppins", 12F);
            horrorCheckBox.ForeColor = Color.Transparent;
            horrorCheckBox.Location = new Point(57, 131);
            horrorCheckBox.Name = "horrorCheckBox";
            horrorCheckBox.Size = new Size(80, 32);
            horrorCheckBox.TabIndex = 7;
            horrorCheckBox.Text = "Horror";
            horrorCheckBox.UseVisualStyleBackColor = true;
            // 
            // scifiCheckBox
            // 
            scifiCheckBox.AutoSize = true;
            scifiCheckBox.Font = new Font("Poppins", 12F);
            scifiCheckBox.ForeColor = Color.Transparent;
            scifiCheckBox.Location = new Point(57, 169);
            scifiCheckBox.Name = "scifiCheckBox";
            scifiCheckBox.Size = new Size(150, 32);
            scifiCheckBox.TabIndex = 8;
            scifiCheckBox.Text = "Science Fiction";
            scifiCheckBox.UseVisualStyleBackColor = true;
            // 
            // romanceCheckBox
            // 
            romanceCheckBox.AutoSize = true;
            romanceCheckBox.Font = new Font("Poppins", 12F);
            romanceCheckBox.ForeColor = Color.Transparent;
            romanceCheckBox.Location = new Point(57, 207);
            romanceCheckBox.Name = "romanceCheckBox";
            romanceCheckBox.Size = new Size(108, 32);
            romanceCheckBox.TabIndex = 9;
            romanceCheckBox.Text = "Romance";
            romanceCheckBox.UseVisualStyleBackColor = true;
            // 
            // mysteryCheckBox
            // 
            mysteryCheckBox.AutoSize = true;
            mysteryCheckBox.Font = new Font("Poppins", 12F);
            mysteryCheckBox.ForeColor = Color.Transparent;
            mysteryCheckBox.Location = new Point(57, 245);
            mysteryCheckBox.Name = "mysteryCheckBox";
            mysteryCheckBox.Size = new Size(154, 32);
            mysteryCheckBox.TabIndex = 10;
            mysteryCheckBox.Text = "Mystery/Thriller";
            mysteryCheckBox.UseVisualStyleBackColor = true;
            // 
            // adventureCheckBox
            // 
            adventureCheckBox.AutoSize = true;
            adventureCheckBox.Font = new Font("Poppins", 12F);
            adventureCheckBox.ForeColor = Color.Transparent;
            adventureCheckBox.Location = new Point(57, 283);
            adventureCheckBox.Name = "adventureCheckBox";
            adventureCheckBox.Size = new Size(114, 32);
            adventureCheckBox.TabIndex = 11;
            adventureCheckBox.Text = "Adventure";
            adventureCheckBox.UseVisualStyleBackColor = true;
            // 
            // fantasyCheckBox
            // 
            fantasyCheckBox.AutoSize = true;
            fantasyCheckBox.Font = new Font("Poppins", 12F);
            fantasyCheckBox.ForeColor = Color.Transparent;
            fantasyCheckBox.Location = new Point(57, 321);
            fantasyCheckBox.Name = "fantasyCheckBox";
            fantasyCheckBox.Size = new Size(94, 32);
            fantasyCheckBox.TabIndex = 12;
            fantasyCheckBox.Text = "Fantasy";
            fantasyCheckBox.UseVisualStyleBackColor = true;
            // 
            // actionCheckBox
            // 
            actionCheckBox.AutoSize = true;
            actionCheckBox.Font = new Font("Poppins", 12F);
            actionCheckBox.ForeColor = Color.Transparent;
            actionCheckBox.Location = new Point(57, 359);
            actionCheckBox.Name = "actionCheckBox";
            actionCheckBox.Size = new Size(82, 32);
            actionCheckBox.TabIndex = 13;
            actionCheckBox.Text = "Action";
            actionCheckBox.UseVisualStyleBackColor = true;
            // 
            // mangaCheckBox
            // 
            mangaCheckBox.AutoSize = true;
            mangaCheckBox.Font = new Font("Poppins", 12F);
            mangaCheckBox.ForeColor = Color.Transparent;
            mangaCheckBox.Location = new Point(57, 397);
            mangaCheckBox.Name = "mangaCheckBox";
            mangaCheckBox.Size = new Size(88, 32);
            mangaCheckBox.TabIndex = 14;
            mangaCheckBox.Text = "Manga";
            mangaCheckBox.UseVisualStyleBackColor = true;
            // 
            // FilterCard
            // 
            AutoScaleDimensions = new SizeF(7F, 15F);
            AutoScaleMode = AutoScaleMode.Font;
            BackColor = Color.FromArgb(127, 23, 52);
            Controls.Add(mangaCheckBox);
            Controls.Add(actionCheckBox);
            Controls.Add(fantasyCheckBox);
            Controls.Add(adventureCheckBox);
            Controls.Add(mysteryCheckBox);
            Controls.Add(romanceCheckBox);
            Controls.Add(scifiCheckBox);
            Controls.Add(horrorCheckBox);
            Controls.Add(genreLbl);
            Controls.Add(filterLbl);
            ForeColor = SystemColors.ControlDark;
            Name = "FilterCard";
            Size = new Size(270, 470);
            ResumeLayout(false);
            PerformLayout();
        }

        #endregion

        private Label filterLbl;
        private Label genreLbl;
        private CheckBox horrorCheckBox;
        private CheckBox scifiCheckBox;
        private CheckBox romanceCheckBox;
        private CheckBox mysteryCheckBox;
        private CheckBox adventureCheckBox;
        private CheckBox fantasyCheckBox;
        private CheckBox actionCheckBox;
        private CheckBox mangaCheckBox;
    }
}
