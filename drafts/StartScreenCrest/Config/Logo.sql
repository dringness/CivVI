-- The main menu shows the logo with the highest Priority. This adds ours above
-- the rest and keeps whatever background movie the game would have played.
INSERT INTO Logos (LogoTexture, LogoMovie, Priority)
SELECT 'CivviCrestLogo.dds', LogoMovie, Priority + 100
FROM Logos ORDER BY Priority DESC LIMIT 1;
